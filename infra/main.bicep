
    // /AttacksonVPC/infra/main.bicep
    
    @description('The environment name (e.g., dev, prod).')
    param environment string = 'dev'
    
    @description('The Azure region for the deployment.')
    param location string = resourceGroup().location
    
    var vnetName = 'vnet-${environment}-attackson'
    var vnetAddressPrefix = '10.0.0.0/16'
    
    module vnet 'modules/network/vnet.bicep' = {
      name: 'vnetDeployment'
      params: {
        location: location
        vnetName: vnetName
        vnetAddressPrefix: vnetAddressPrefix
      }
    }
    
    output vnetId string = vnet.outputs.vnetId
  