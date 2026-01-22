output "aurora_endpoint" {
  value = aws_rds_cluster.aurora.endpoint
}

output "aurora_reader_endpoint" {
  value = aws_rds_cluster.aurora.reader_endpoint
}

output "dynamodb_table_name" {
  value = aws_dynamodb_table.sessions.name
}

output "accounts_table_name" {
  value = aws_dynamodb_table.accounts.name
}

output "transactions_cache_table_name" {
  value = aws_dynamodb_table.transactions_cache.name
}

output "redis_endpoint" {
  value = aws_elasticache_replication_group.redis.primary_endpoint_address
}
