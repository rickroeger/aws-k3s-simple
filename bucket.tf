#create de S3 Bucket
resource "aws_s3_bucket" "s3-general" {
  bucket = format("s3-%s-%s-general", var.app, var.environment)
}

#copy the initial kubernetes config file
resource "aws_s3_object" "copy_file" {
  bucket = aws_s3_bucket.s3-general.bucket
  source = "${path.module}/kubernetes/initial.yaml"
  key    = "kubernetes/initial.yaml"
  etag   = filemd5("${path.module}/kubernetes/initial.yaml")
}
