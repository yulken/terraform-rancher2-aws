variable "project_domain" {
  type        = string
  description = <<-EOT
    The project domain. An fqdn, eg. "test.example.com".
  EOT
  validation {
    condition = can(regex(
      "^(?:https?://)?[[:alpha:]](?:[[:alnum:]\\p{Pd}]{1,63}\\.)+[[:alnum:]\\p{Pd}]{1,62}[[:alnum:]](?::[[:digit:]]{1,5})?$",
      var.project_domain
    ))
    error_message = "Must be a fully qualified domain name."
  }
}
variable "rancher_version" {
  type        = string
  description = <<-EOT
    The version of rancher to install.
  EOT
}
variable "rke2_version" {
  type        = string
  description = <<-EOT
    The version of rke2 powering the cluster.
    This is used for determining ingress configuration.
  EOT
  validation {
    condition     = can(regex("^v?[0-9]+\\.[0-9]+\\.[0-9]+.*$", var.rke2_version))
    error_message = "The rke2_version must be a valid version string, e.g., 'v1.28.4+rke2r1'."
  }
}
variable "rancher_helm_repo" {
  type        = string
  description = <<-EOT
    The Helm repository to retrieve charts from.
  EOT
  default     = "https://releases.rancher.com/server-charts"
}
variable "rancher_helm_channel" {
  type        = string
  description = <<-EOT
    The Helm repository channel retrieve charts from.
    Can be "latest" or "stable", defaults to "stable".
  EOT
  default     = "stable"
}
variable "rancher_helm_chart_use_strategy" {
  type        = string
  description = <<-EOT
    The strategy to use for Rancher's Helm chart values.
    Options include: "default", "merge", or "provide".
    Default will tell the module to use our suggested default configuration.
    Merge will merge our default suggestions with your supplied configuration, anything you supply will override the default.
    Provide will ignore our default suggestions and use the configuration provided in the rancher_helm_chart_values argument.
  EOT
  default     = "default"
}
variable "rancher_helm_chart_values" {
  type        = string
  description = <<-EOT
    A base64 encoded, json encoded key/value map of Helm arguments to pass to the Rancher helm chart.
    This will be ignored if the rancher_helm_chart_use_strategy argument is set to "default".
    eg.
    {
      "hostname"                  : "rancher.example.com",
      "replicas"                  : "1",
      "bootstrapPassword"         : "admin",
      "ingress.enabled"           : "true",
      "ingress.tls.source"        : "secret",
      "ingress.tls.secretName"    : "tls-rancher-ingress",
      "privateCA"                 : "true",
      "agentTLSMode"              : "system-store"
    }
  EOT
  default     = "e30="
  sensitive   = true
}
variable "ca_certs" {
  type        = string
  description = <<-EOT
    The base64 encoded pem encoded contents of the certificate chain used to sign Rancher's TLS cert.
  EOT
}
variable "public_cert" {
  type        = string
  description = <<-EOT
    The base64 encoded pem encoded contents of the certificate to use as Rancher's TLS cert.
  EOT
}
variable "private_key" {
  type        = string
  description = <<-EOT
    The base64 encoded pem encoded contents of the private key to use with Rancher's TLS cert.
  EOT
}
# tflint-ignore: terraform_unused_declarations
variable "acme_server_url" {
  type        = string
  description = <<-EOT
    The ACME server url used to issue the certs. It is part of the shared install inputs and is projected onto the
    chart's letsEncrypt.environment by the root module; this template does not issue certificates itself.
  EOT
  default     = "https://acme-v02.api.letsencrypt.org/directory"
}
variable "acme_environment" {
  type        = string
  description = <<-EOT
    The Rancher chart's ACME environment ("staging" or "production"), derived from acme_server_url by the root
    module. It is only used when the helm values switch ingress.tls.source to letsEncrypt, which makes the chart's
    Issuer, rather than this module's certificate, the owner of tls-rancher-ingress.
  EOT
  default     = "production"
  validation {
    condition     = contains(["staging", "production"], var.acme_environment)
    error_message = "Must be either 'staging' or 'production'."
  }
}
