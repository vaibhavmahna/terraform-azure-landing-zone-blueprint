provider "azurerm" {
  features {
    # The storage account has no public access, so manage it through Azure Resource Manager only
    storage {
      data_plane_available = false
    }
  }
}
