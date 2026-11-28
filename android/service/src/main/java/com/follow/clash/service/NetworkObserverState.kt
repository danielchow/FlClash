package com.follow.clash.service

import java.net.Inet4Address
import java.net.InetAddress

data class RouteCandidate(
    val isDefaultRoute: Boolean,
    val hasGateway: Boolean,
    val gateway: InetAddress?,
)

data class LinkSnapshot(
    val dnsList: List<String>,
    val interfaceName: String,
    val defaultGateway: String,
    val routableAddresses: Set<String>,
    val linkAddresses: Set<String>,
)

data class InterfaceUpdate(
    val interfaceName: String,
    val gateway: String,
    val notify: Boolean,
)

data class NetworkObserverActions(
    val dnsList: List<String>? = null,
    val interfaceUpdate: InterfaceUpdate? = null,
    val resetNetwork: Boolean = false,
)

fun selectDefaultIpv4Gateway(candidates: List<RouteCandidate>): String {
    for (route in candidates) {
        if (!route.isDefaultRoute || !route.hasGateway) continue
        val gw = route.gateway as? Inet4Address ?: continue
        if (!gw.isAnyLocalAddress && !gw.isLoopbackAddress && gw.isSiteLocalAddress) {
            return gw.hostAddress.orEmpty()
        }
    }
    return ""
}

fun extractRoutableAddresses(addresses: Iterable<InetAddress>): Set<String> = buildSet {
    for (addr in addresses) {
        if (addr.isAnyLocalAddress ||
            addr.isLoopbackAddress ||
            addr.isLinkLocalAddress ||
            addr.isMulticastAddress
        ) {
            continue
        }
        addr.hostAddress?.let(::add)
    }
}

class NetworkObserverState {
    private var currentDnsList: List<String> = emptyList()
    private var hadConfiguredNetwork: Boolean = false
    private var currentNetworkId: Long? = null
    private var pendingNetworkReset: Boolean = false
    private var currentInterfaceName: String = ""
    private var currentGateway: String = ""
    private var currentRoutableAddresses: Set<String> = emptySet()
    private var currentLinkAddresses: Set<String> = emptySet()

    fun reconcile(preferredNetworkId: Long?, link: LinkSnapshot?): NetworkObserverActions {
        if (preferredNetworkId == null) {
            val dnsAction = if (currentDnsList.isNotEmpty()) {
                currentDnsList = emptyList()
                emptyList<String>()
            } else {
                null
            }
            currentNetworkId = null
            currentRoutableAddresses = emptySet()
            currentLinkAddresses = emptySet()
            if (hadConfiguredNetwork) {
                pendingNetworkReset = true
            }
            val ifaceUpdate = if (currentInterfaceName.isNotEmpty() || currentGateway.isNotEmpty()) {
                currentInterfaceName = ""
                currentGateway = ""
                InterfaceUpdate("", "", notify = true)
            } else {
                null
            }
            return NetworkObserverActions(dnsList = dnsAction, interfaceUpdate = ifaceUpdate)
        }

        if (link == null || link.interfaceName.isEmpty()) {
            return NetworkObserverActions()
        }

        val dnsAction = if (link.dnsList != currentDnsList) {
            currentDnsList = link.dnsList
            link.dnsList
        } else {
            null
        }

        val resetNeeded = pendingNetworkReset ||
            (currentNetworkId != null && currentNetworkId != preferredNetworkId) ||
            (currentInterfaceName.isNotEmpty() && currentInterfaceName != link.interfaceName) ||
            (currentRoutableAddresses.isNotEmpty() &&
                link.routableAddresses.isNotEmpty() &&
                currentRoutableAddresses != link.routableAddresses)
        val ifaceChanged = link.interfaceName != currentInterfaceName ||
            link.defaultGateway != currentGateway
        val linkChanged = link.linkAddresses != currentLinkAddresses

        hadConfiguredNetwork = true
        currentNetworkId = preferredNetworkId
        pendingNetworkReset = false
        currentInterfaceName = link.interfaceName
        currentGateway = link.defaultGateway
        if (resetNeeded || link.routableAddresses.isNotEmpty()) {
            currentRoutableAddresses = link.routableAddresses
        }
        currentLinkAddresses = link.linkAddresses

        if (resetNeeded) {
            return NetworkObserverActions(
                dnsList = dnsAction,
                interfaceUpdate = InterfaceUpdate(link.interfaceName, link.defaultGateway, notify = false),
                resetNetwork = true,
            )
        }
        if (ifaceChanged || linkChanged) {
            return NetworkObserverActions(
                dnsList = dnsAction,
                interfaceUpdate = InterfaceUpdate(link.interfaceName, link.defaultGateway, notify = true),
            )
        }
        return NetworkObserverActions(dnsList = dnsAction)
    }
}
