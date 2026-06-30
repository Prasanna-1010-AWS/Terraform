output "replica_bucket_name" { value = try(aws_s3_bucket.replica[0].bucket, null) }
output "replica_bucket_arn" { value = try(aws_s3_bucket.replica[0].arn, null) }
