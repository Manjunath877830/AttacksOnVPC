    exit 1
fi

# --- Naming Convention ---
# The prefix is defined in the parameters file (e.g., dev.parameters.json)
# This script assumes jq is installed for parsing JSON output from Azure CLI.
PREFIX="vpcsec-${ENVIRONMENT}"
RESOURCE_GROUP="rg-${ENVIRONMENT}-attackson"
LOCATION="eastus"
VNET_NAME="${PREFIX}-vnet"
NSG_NAME="${PREFIX}-nsg"
LOG_ANALYTICS_NAME="${PREFIX}-la"
FLOW_LOG_NAME="${PREFIX}-flowlog"
SUBNET_NAME="default"
EXPECTED_SUBNET_PREFIX="10.1.0.0/24"

# Helper function for logging test results
_test_case() {

# Test Case 2: VNet Creation, Region, and Address Space
echo "Checking Virtual Network..."
az network vnet show --resource-group "$RESOURCE_GROUP" --name "$VNET_NAME" > /dev/null
_test_case "VNet [$VNET_NAME] exists"

# Test Case 3: Subnet Creation and Address Space
echo "Checking Subnet..."
actual_subnet_prefix=$(az network vnet subnet show --resource-group "$RESOURCE_GROUP" --vnet-name "$VNET_NAME" --name "$SUBNET_NAME" --query "addressPrefix" -o tsv)
_test_case "Subnet [$SUBNET_NAME] exists"
[[ "$actual_subnet_prefix" == "$EXPECTED_SUBNET_PREFIX" ]]
_test_case "Subnet address prefix matches '$EXPECTED_SUBNET_PREFIX'"

# Test Case 4: NSG Creation and Association
echo "Checking Network Security Group..."
expected_nsg_id=$(az network nsg show --resource-group "$RESOURCE_GROUP" --name "$NSG_NAME" --query "id" -o tsv)
_test_case "NSG [$NSG_NAME] exists"

actual_associated_nsg_id=$(az network vnet subnet show --resource-group "$RESOURCE_GROUP" --vnet-name "$VNET_NAME" --name "$SUBNET_NAME" --query "networkSecurityGroup.id" -o tsv)
[[ "$actual_associated_nsg_id" == "$expected_nsg_id" ]]
_test_case "Subnet is associated with the correct NSG [$NSG_NAME]"

# Test Case 5: Core Logging and Analytics Resources
echo "Checking Logging and Analytics Resources..."
az monitor log-analytics workspace show --resource-group "$RESOURCE_GROUP" --workspace-name "$LOG_ANALYTICS_NAME" > /dev/null
_test_case "Log Analytics Workspace [$LOG_ANALYTICS_NAME] exists"

# Storage account has a unique suffix, so we find it by prefix
storage_account_id=$(az storage account list --resource-group "$RESOURCE_GROUP" --query "[?starts_with(name, '${PREFIX}st')].id" -o tsv)
[[ -n "$storage_account_id" ]]
_test_case "Storage Account with prefix [${PREFIX}st] exists"

# Test Case 6: NSG Flow Log Configuration
echo "Checking NSG Flow Log Configuration..."
network_watcher_name="NetworkWatcher_${LOCATION}"
flow_log_json=$(az network watcher flow-log show --location "$LOCATION" --name "$FLOW_LOG_NAME" --query "{enabled:enabled, target:targetResourceId, storageId:storageId, workspaceId:flowAnalyticsConfiguration.networkWatcherFlowAnalyticsConfiguration.workspaceResourceId}" -o json)
_test_case "Flow Log [$FLOW_LOG_NAME] exists"

[[ "$(echo "$flow_log_json" | jq -r '.enabled')" == "true" ]]
_test_case "Flow Log is enabled"

[[ "$(echo "$flow_log_json" | jq -r '.target')" == "$expected_nsg_id" ]]
_test_case "Flow Log targets correct NSG"

[[ "$(echo "$flow_log_json" | jq -r '.storageId')" == "$storage_account_id" ]]
_test_case "Flow Log targets correct Storage Account"

expected_workspace_id=$(az monitor log-analytics workspace show --resource-group "$RESOURCE_GROUP" --workspace-name "$LOG_ANALYTICS_NAME" --query id -o tsv)
[[ "$(echo "$flow_log_json" | jq -r '.workspaceId')" == "$expected_workspace_id" ]]
_test_case "Flow Log targets correct Log Analytics Workspace"

echo "--- All tests passed successfully! ---"

