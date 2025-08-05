@description('The Azure region for the deployment.')
param location string

@description('The name of the Virtual Network.')
param vnetName string

@description('The address space for the Virtual Network.')
param vnetAddressPrefix string

@description('The ID of the Network Security Group to associate with the default subnet.')
param nsgId string

resource virtualNetwork 'Microsoft.Network/virtualNetworks@2022-07-01' = {
  name: vnetName
  location: location
  properties: {
    addressSpace: {
      addressPrefixes: [
        vnetAddressPrefix
      ]
    }
    subnets: [
      {
        name: 'default'
        properties: {
          addressPrefix: '10.0.1.0/24'
          networkSecurityGroup: {
            id: nsgId
          }
        }
      }
    ]
  }
}

output vnetId string = virtualNetwork.id

