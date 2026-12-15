mock_provider "google" {}

run "plan_dev" {
  command = plan

  assert {
    condition     = length(module.compute_network.compute_subnetwork_ids) == 2
    error_message = "Esperadas duas subnets."
  }

  assert {
    condition     = length(module.compute_instance.compute_instance_ids) == 1
    error_message = "Esperada uma VM."
  }

  assert {
    condition     = length(module.container_cluster.container_node_pool_ids) == 1
    error_message = "Esperado um node pool."
  }
}
