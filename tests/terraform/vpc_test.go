// ============================================================================
// ФАЙЛ: vpc_test.go
// ОПИСАНИЕ: Terratest — валидация VPC-модуля Terraform
// ВЕРСИЯ: 1.0.0
// ЗАПУСК: cd tests/terraform && go test -v -run TestVPCModule
// ============================================================================

package test

import (
 "testing"

 "github.com/gruntwork-io/terratest/modules/terraform"
 "github.com/stretchr/testify/assert"
)

func TestVPCModule(t *testing.T) {
 t.Parallel()

 terraformOptions := &terraform.Options{
  TerraformDir: "../../infra/modules/vpc",

  Vars: map[string]interface{}{
   "environment":        "test",
   "vpc_cidr":           "10.0.0.0/16",
   "availability_zones": []string{"us-east-1a", "us-east-1b", "us-east-1c"},
   "private_subnets":    []string{"10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"},
   "public_subnets":     []string{"10.0.101.0/24", "10.0.102.0/24", "10.0.103.0/24"},
   "enable_nat_gateway": true,
   "enable_vpn_gateway": false,
   "single_nat_gateway": true,
   "enable_flow_logs":   true,
  },

  NoColor: true,
 }

 defer terraform.Destroy(t, terraformOptions)
 terraform.InitAndApply(t, terraformOptions)

 vpcID := terraform.Output(t, terraformOptions, "vpc_id")
 vpcCIDR := terraform.Output(t, terraformOptions, "vpc_cidr_block")

 assert.NotEmpty(t, vpcID, "VPC ID should not be empty")
 assert.Equal(t, "10.0.0.0/16", vpcCIDR, "VPC CIDR should match")

 privateSubnetIDs := terraform.OutputList(t, terraformOptions, "private_subnet_ids")
 publicSubnetIDs := terraform.OutputList(t, terraformOptions, "public_subnet_ids")

 assert.Len(t, privateSubnetIDs, 3, "Should have 3 private subnets")
 assert.Len(t, publicSubnetIDs, 3, "Should have 3 public subnets")
}
