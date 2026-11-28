package com.follow.clash.service

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import java.net.InetAddress

class NetworkObserverStateTest {

    private fun snapshot(
        ifName: String,
        gateway: String = "",
        dns: List<String> = listOf("1.1.1.1:53"),
        routable: Set<String> = setOf("192.168.50.31"),
        all: Set<String> = routable,
    ) = LinkSnapshot(
        dnsList = dns,
        interfaceName = ifName,
        defaultGateway = gateway,
        routableAddresses = routable,
        linkAddresses = all,
    )

    @Test
    fun selectDefaultIpv4GatewayFiltersCellularUnspecifiedAndPublicGateways() {
        val cellularZero = RouteCandidate(
            isDefaultRoute = true,
            hasGateway = true,
            gateway = InetAddress.getByName("0.0.0.0"),
        )
        val loopback = RouteCandidate(
            isDefaultRoute = true,
            hasGateway = true,
            gateway = InetAddress.getByName("127.0.0.1"),
        )
        val ipv6 = RouteCandidate(
            isDefaultRoute = true,
            hasGateway = true,
            gateway = InetAddress.getByName("fe80::1"),
        )
        val nonDefault = RouteCandidate(
            isDefaultRoute = false,
            hasGateway = true,
            gateway = InetAddress.getByName("192.168.1.1"),
        )
        val lanRouter = RouteCandidate(
            isDefaultRoute = true,
            hasGateway = true,
            gateway = InetAddress.getByName("192.168.50.1"),
        )

        assertEquals("", selectDefaultIpv4Gateway(listOf(cellularZero, loopback, ipv6, nonDefault)))
        assertEquals(
            "192.168.50.1",
            selectDefaultIpv4Gateway(listOf(cellularZero, ipv6, lanRouter)),
        )
    }

    @Test
    fun initialAvailabilityUpdatesInterfaceWithoutHardReset() {
        val state = NetworkObserverState()

        val first = state.reconcile(1L, snapshot("wlan0", gateway = "192.168.50.1"))
        assertEquals(listOf("1.1.1.1:53"), first.dnsList)
        assertEquals(InterfaceUpdate("wlan0", "192.168.50.1", notify = true), first.interfaceUpdate)
        assertFalse(first.resetNetwork)

        val repeat = state.reconcile(1L, snapshot("wlan0", gateway = "192.168.50.1"))
        assertNull(repeat.dnsList)
        assertNull(repeat.interfaceUpdate)
        assertFalse(repeat.resetNetwork)
    }

    @Test
    fun deferredLinkPropertiesOnSwitchTriggersResetOnceInterfaceArrives() {
        val state = NetworkObserverState()
        state.reconcile(1L, snapshot("wlan0", gateway = "192.168.50.1"))

        val beforeProps = state.reconcile(2L, null)
        assertNull(beforeProps.interfaceUpdate)
        assertFalse(beforeProps.resetNetwork)

        val withProps = state.reconcile(
            2L,
            snapshot(
                ifName = "rmnet_data0",
                gateway = "",
                dns = listOf("8.8.8.8:53"),
                routable = setOf("10.12.34.56"),
            ),
        )
        assertEquals(InterfaceUpdate("rmnet_data0", "", notify = false), withProps.interfaceUpdate)
        assertTrue(withProps.resetNetwork)
    }

    @Test
    fun networkLossClearsInterfaceOnceAndRecoveryResetsNetwork() {
        val state = NetworkObserverState()
        state.reconcile(1L, snapshot("wlan0", gateway = "192.168.50.1"))

        val lost = state.reconcile(null, null)
        assertEquals(InterfaceUpdate("", "", notify = true), lost.interfaceUpdate)
        assertFalse(lost.resetNetwork)

        val stillLost = state.reconcile(null, null)
        assertNull(stillLost.interfaceUpdate)
        assertFalse(stillLost.resetNetwork)

        val recovered = state.reconcile(1L, snapshot("wlan0", gateway = "192.168.50.1"))
        assertEquals(InterfaceUpdate("wlan0", "192.168.50.1", notify = false), recovered.interfaceUpdate)
        assertTrue(recovered.resetNetwork)
    }

    @Test
    fun sameNetworkIpv6RenumberingResetsWhileLinkLocalChurnOnlyNotifies() {
        val state = NetworkObserverState()
        val initialAddrs = extractRoutableAddresses(
            listOf(
                InetAddress.getByName("2001:db8:1::10"),
                InetAddress.getByName("fe80::1"),
            ),
        )
        state.reconcile(
            1L,
            snapshot(
                ifName = "rmnet_data0",
                routable = initialAddrs,
                all = setOf("2001:db8:1::10", "fe80::1"),
            ),
        )

        val linkLocalChurn = state.reconcile(
            1L,
            snapshot(
                ifName = "rmnet_data0",
                routable = initialAddrs,
                all = setOf("2001:db8:1::10", "fe80::2"),
            ),
        )
        assertEquals(InterfaceUpdate("rmnet_data0", "", notify = true), linkLocalChurn.interfaceUpdate)
        assertFalse(linkLocalChurn.resetNetwork)

        val renumbered = state.reconcile(
            1L,
            snapshot(
                ifName = "rmnet_data0",
                routable = setOf("2001:db8:2::20"),
                all = setOf("2001:db8:2::20", "fe80::2"),
            ),
        )
        assertEquals(InterfaceUpdate("rmnet_data0", "", notify = false), renumbered.interfaceUpdate)
        assertTrue(renumbered.resetNetwork)
    }

    @Test
    fun twoStepRenumberingThroughLinkLocalOnlyStateResetsOnlyWhenIpChanges() {
        val state = NetworkObserverState()
        state.reconcile(
            1L,
            snapshot(
                ifName = "wlan0",
                gateway = "192.168.1.1",
                routable = setOf("192.168.1.5"),
                all = setOf("192.168.1.5", "fe80::1"),
            ),
        )

        val transientLinkLocal = state.reconcile(
            1L,
            snapshot(
                ifName = "wlan0",
                gateway = "192.168.1.1",
                routable = emptySet(),
                all = setOf("fe80::1"),
            ),
        )
        assertFalse(transientLinkLocal.resetNetwork)
        assertEquals(InterfaceUpdate("wlan0", "192.168.1.1", notify = true), transientLinkLocal.interfaceUpdate)

        val sameIpReturned = state.reconcile(
            1L,
            snapshot(
                ifName = "wlan0",
                gateway = "192.168.1.1",
                routable = setOf("192.168.1.5"),
                all = setOf("192.168.1.5", "fe80::1"),
            ),
        )
        assertFalse(sameIpReturned.resetNetwork)
        assertEquals(InterfaceUpdate("wlan0", "192.168.1.1", notify = true), sameIpReturned.interfaceUpdate)

        val dropAgain = state.reconcile(
            1L,
            snapshot(
                ifName = "wlan0",
                gateway = "192.168.1.1",
                routable = emptySet(),
                all = setOf("fe80::1"),
            ),
        )
        assertFalse(dropAgain.resetNetwork)

        val newIpAssigned = state.reconcile(
            1L,
            snapshot(
                ifName = "wlan0",
                gateway = "10.0.0.1",
                routable = setOf("10.0.0.42"),
                all = setOf("10.0.0.42", "fe80::1"),
            ),
        )
        assertTrue(newIpAssigned.resetNetwork)
        assertEquals(InterfaceUpdate("wlan0", "10.0.0.1", notify = false), newIpAssigned.interfaceUpdate)
    }

    @Test
    fun transientUnconfiguredCandidateDisappearingDoesNotSpuriouslyResetActiveNetwork() {
        val state = NetworkObserverState()
        state.reconcile(1L, snapshot("wlan0", gateway = "192.168.50.1"))

        val candidateWithoutProps = state.reconcile(2L, null)
        assertNull(candidateWithoutProps.dnsList)
        assertNull(candidateWithoutProps.interfaceUpdate)
        assertFalse(candidateWithoutProps.resetNetwork)

        val fallbackToSameActive = state.reconcile(1L, snapshot("wlan0", gateway = "192.168.50.1"))
        assertNull(fallbackToSameActive.dnsList)
        assertNull(fallbackToSameActive.interfaceUpdate)
        assertFalse(fallbackToSameActive.resetNetwork)
    }
}
