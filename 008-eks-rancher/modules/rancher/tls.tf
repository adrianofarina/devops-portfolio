# Zero-Cost 2-Tier Self-Signed TLS Certificate Chain for AWS ALB (Imported into ACM)

resource "tls_private_key" "ca" {
  algorithm = "RSA"
  rsa_bits  = 2048
}

resource "tls_self_signed_cert" "ca" {
  private_key_pem = tls_private_key.ca.private_key_pem

  subject {
    common_name  = "DevOps Portfolio Lab Root CA"
    organization = "DevOps Portfolio Lab"
  }

  is_ca_certificate     = true
  validity_period_hours = 8760

  allowed_uses = [
    "cert_signing",
    "crl_signing",
  ]
}

resource "tls_private_key" "this" {
  algorithm = "RSA"
  rsa_bits  = 2048
}

resource "tls_cert_request" "this" {
  private_key_pem = tls_private_key.this.private_key_pem

  subject {
    common_name  = "*.${var.aws_region}.elb.amazonaws.com"
    organization = "DevOps Portfolio Lab"
  }

  dns_names = [
    "*.${var.aws_region}.elb.amazonaws.com",
    "*.elb.amazonaws.com",
    var.rancher_hostname,
  ]
}

resource "tls_locally_signed_cert" "this" {
  cert_request_pem   = tls_cert_request.this.cert_request_pem
  ca_private_key_pem = tls_private_key.ca.private_key_pem
  ca_cert_pem        = tls_self_signed_cert.ca.cert_pem

  validity_period_hours = 8760

  allowed_uses = [
    "key_encipherment",
    "digital_signature",
    "server_auth",
  ]
}

resource "aws_acm_certificate" "this" {
  private_key       = tls_private_key.this.private_key_pem
  certificate_body  = tls_locally_signed_cert.this.cert_pem
  certificate_chain = tls_self_signed_cert.ca.cert_pem

  tags = {
    Name        = "${var.environment}-rancher-self-signed"
    Environment = var.environment
  }

  lifecycle {
    create_before_destroy = true
  }
}
