output "data_lake_bucket_name" {
  value = aws_s3_bucket.data_lake.id
}

output "logs_bucket_name" {
  value = aws_s3_bucket.logs.id
}
