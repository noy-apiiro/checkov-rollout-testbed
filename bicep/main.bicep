param location string = 'eastus'

resource sa 'Microsoft.Storage/storageAccounts@2021-04-01' = {
  name: 'insecurebicepstg'
  location: location
  sku: {
    name: 'Standard_LRS'
  }
  kind: 'StorageV2'
  properties: {
    supportsHttpsTrafficOnly: false
    minimumTlsVersion: 'TLS1_0'
    allowBlobPublicAccess: true
    allowSharedKeyAccess: true
    networkAcls: {
      defaultAction: 'Allow'
      bypass: 'AzureServices'
    }
  }
}

resource sqlServer 'Microsoft.Sql/servers@2021-02-01-preview' = {
  name: 'sqlweakbicep'
  location: location
  properties: {
    administratorLogin: 'sqladmin'
    administratorLoginPassword: 'P@ssw0rd1'
    publicNetworkAccess: 'Enabled'
    minimalTlsVersion: '1.0'
  }
}

resource fw 'Microsoft.Sql/servers/firewallRules@2021-02-01-preview' = {
  parent: sqlServer
  name: 'allow-all'
  properties: {
    startIpAddress: '0.0.0.0'
    endIpAddress: '255.255.255.255'
  }
}

resource aks 'Microsoft.ContainerService/managedClusters@2021-05-01' = {
  name: 'aksweakbicep'
  location: location
  properties: {
    dnsPrefix: 'weak'
    enableRBAC: false
    agentPoolProfiles: [
      {
        name: 'np1'
        count: 1
        vmSize: 'Standard_D2_v2'
        mode: 'System'
      }
    ]
    networkProfile: {
      networkPlugin: 'kubenet'
      networkPolicy: 'none'
    }
  }
}
