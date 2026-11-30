output "rancher_alb_hostname" {
  description = "Public DNS hostname of the AWS Application Load Balancer for Rancher"
  value       = kubernetes_ingress_v1.rancher.status[0].load_balancer[0].ingress[0].hostname
}

output "rancher_url" {
  description = "HTTPS URL to access Rancher Manager UI and REST API"
  value       = "https://${kubernetes_ingress_v1.rancher.status[0].load_balancer[0].ingress[0].hostname}"
}

output "acm_certificate_arn" {
  description = "ARN of the leaf certificate imported into AWS ACM"
  value       = aws_acm_certificate.this.arn
}

output "alb_ca_cert_pem" {
  description = "PEM-encoded Root CA certificate that signs the Rancher ALB certificate"
  value       = tls_self_signed_cert.ca.cert_pem
}
