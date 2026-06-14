// ============================================================================
// ФАЙЛ: eks_test.go
// ОПИСАНИЕ: Terratest — валидация EKS-кластера
// ВЕРСИЯ: 1.0.0
// ============================================================================

package test

import (
 "testing"

 "github.com/gruntwork-io/terratest/modules/terraform"
 "github.com/stretchr/testify/assert"
)

func TestEKSClusterModule(t *testing.T) {
 t.Parallel()

 terraformOptions := &terraform.Options{
  TerraformDir: "../../infra/modules/eks",

  Vars: map[string]interface{}{
   "environment":         "test",
   "cluster_name":        "nestjs-test",
   "cluster_version":     "1.30",
   "vpc_id":              "vpc-12345678",
   "private_subnet_ids":  []string{"subnet-1", "subnet-2", "subnet-3"},
   "node_group_min_size": 1,
   "node_group_max_size": 3,
   "node_group_desired":  2,
   "node_instance_types": []string{"t3.medium"},
  },

  NoColor: true,
 }

 defer terraform.Destroy(t, terraformOptions)
 terraform.InitAndApply(t, terraformOptions)

 clusterName := terraform.Output(t, terraformOptions, "cluster_name")
 clusterEndpoint := terraform.Output(t, terraformOptions, "cluster_endpoint")
 clusterCAData := terraform.Output(t, terraformOptions, "cluster_certificate_authority_data")

 assert.Equal(t, "nestjs-test", clusterName)
 assert.NotEmpty(t, clusterEndpoint, "Cluster endpoint should not be empty")
 assert.NotEmpty(t, clusterCAData, "CA data should not be empty")

 nodeGroupARN := terraform.Output(t, terraformOptions, "node_group_arn")
 assert.Contains(t, nodeGroupARN, "nestjs-test", "Node group ARN should contain cluster name")
}
