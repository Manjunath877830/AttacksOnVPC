echo "Creating resource group: $RESOURCE_GROUP"
az group create --name "$RESOURCE_GROUP" --location "$LOCATION" --output none

echo "Deploying ARM Template for environment: $ENVIRONMENT"
az deployment group create \
  --resource-group "$RESOURCE_GROUP" \
  --template-file ../../templates/azuredeploy.json \
  --parameters ../parameters/${ENVIRONMENT}.parameters.json
  
echo "Deployment complete."

