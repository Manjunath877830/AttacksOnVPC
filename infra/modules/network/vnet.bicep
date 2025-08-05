
  
    // /AttacksonVPC/infra/modules/network/vnet.bicep
    
    @description('The Azure region for the deployment.')
    param location string
    
    @description('The name of the Virtual Network.')
    param vnetName string
    
    @description('The address space for the Virtual Network.')
    param vnetAddressPrefix string
    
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
            }
          }
        ]
      }
    }
    
    output vnetId string = virtualNetwork.id
    