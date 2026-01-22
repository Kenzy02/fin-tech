output "vpc_id" {
  value = module.network.vpc_id
}

output "alb_dns_name" {
  value = module.compute.alb_dns_name
}

output "aurora_endpoint" {
  value = module.database.aurora_endpoint
}

output "dynamodb_table_name" {
  value = module.database.dynamodb_table_name
}

output "accounts_table_name" {
  value = module.database.accounts_table_name
}

output "transactions_cache_table_name" {
  value = module.database.transactions_cache_table_name
}

output "redis_endpoint" {
  value = module.database.redis_endpoint
}

output "ecr_repository_url" {
  value = module.compute.ecr_repository_url
}
