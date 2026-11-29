//go:build !(darwin || linux) || android

package core

import "io/fs"

func initOwnership(homeDir string) {}

func scheduleReclaimOwnership() {}

func reclaimDirOwnership(path string) {}

func reclaimFileOwnership(path string) {}

func validateStagedOutboxFileInfo(info fs.FileInfo) error {
	if !info.Mode().IsRegular() {
		return &MethodError{Code: "invalid_arguments", Message: "staged file must be a regular file"}
	}
	return nil
}
