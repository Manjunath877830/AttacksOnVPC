
## Prerequisites

- [Azure CLI](https://docs.microsoft.com/cli/azure/install-azure-cli)
- [Azure PowerShell](https://docs.microsoft.com/powershell/azure/install-az-ps) (for simulation/detection scripts)
- [jq](https://stedolan.github.io/jq/download/) (a command-line JSON processor required by the test script)
- An active Azure subscription
- Authenticated to Azure via both tools:
  - `az login`
  - `Connect-AzAccount`

## How to Use

This project uses a combination of shell scripts for deployment and PowerShell scripts for attack simulation and detection.

### Step 1: Deploy and Test the Infrastructure

This step uses shell scripts to deploy the ARM template and then immediately validates the deployment.

1. Open a bash terminal (like Git Bash on Windows or any Linux/macOS terminal).

2. Navigate to the `infra/scripts` directory:
   ```sh
   cd infra/scripts
   ```

3. Make the scripts executable:
   ```sh
   chmod +x deploy.sh test.sh
   ```

4. Run the deployment script for the `dev` environment:
   ```sh
   ./deploy.sh dev
   ```
   This script will create a resource group named `rg-dev-attackson` and deploy all the resources. After the deployment is complete, it will automatically run `test.sh` to validate the infrastructure. Look for the **"--- All tests passed successfully! ---"** message at the end.

### Step 2: Deploy a Target Virtual Machine

Manually deploy a basic Azure Virtual Machine into the `default` subnet inside the `rg-dev-attackson` resource group. Once deployed, find and note its **Public IP address**. This VM will be the target of our simulated attacks.

### Step 3: Simulate Attacks

Run the attack simulation script against your VM's Public IP address. This script requires PowerShell.

```powershell
# In a PowerShell terminal, from the infra/scripts directory:
./simulate_attacks.ps1 -TargetIpAddress "YOUR_VM_PUBLIC_IP"
### Step 3: Detect the Attacks +### Step 4: Detect the Attacks

Wait 5-15 minutes for the logs to be ingested. Then, run the detection script. It will query the logs and display the results in the console.