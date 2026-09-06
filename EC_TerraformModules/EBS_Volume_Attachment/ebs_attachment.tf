resource "aws_volume_attachment" "this" {
  volume_id    = var.volume_id
  instance_id  = var.instance_id
  device_name  = var.device_name
  force_detach = var.force_detach
  skip_destroy = var.skip_destroy
}
