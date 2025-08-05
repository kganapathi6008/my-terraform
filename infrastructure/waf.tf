variable "all_ip_domains" {
  description = "Domains that should work for all allowed IPs"
  type        = list(string)
  default     = ["lookup.itckanerika.co.uk", "notifications.itckanerika.co.uk", "legacy.itckanerika.co.uk"]
}

variable "spain_ip_domains" {
  description = "Domains that should work for Spain IPs only"
  type        = list(string)
  default     = ["dvla.itckanerika.co.uk", "ocr.itckanerika.co.uk", "auditing.itckanerika.co.uk"]
}

variable "enable_waf" {
  type    = bool
  default = false  # Set to true only in production
}

variable "waf_allowed_ip_cidr_blocks" {
  description = "Map of IP address categories to allow"
  type        = map(list(string))
}

# Define an IP Set for all offices
resource "aws_wafv2_ip_set" "all_office_allowed_ip_set" {
  count       = var.enable_waf ? 1 : 0
  name        = "${var.environment}-All-Office-Allowed-IP-Set"
  description = "Allow all office IP addresses for ${var.environment} services"
  scope       = "REGIONAL"
  ip_address_version = "IPV4"

  addresses = flatten([for ip_list in values(var.waf_allowed_ip_cidr_blocks) : ip_list])
}

# Define an IP Set for Spain office only
resource "aws_wafv2_ip_set" "spain_office_allowed_ip_set" {
  count       = var.enable_waf ? 1 : 0
  name        = "${var.environment}-Spain-Office-Allowed-IP-Set"
  description = "Allow only Spain office IP addresses for ${var.environment} services"
  scope       = "REGIONAL"
  ip_address_version = "IPV4"

  addresses = var.waf_allowed_ip_cidr_blocks.spain_office
}

# WAF Web ACL for both services
resource "aws_wafv2_web_acl" "shared_web_acl" {
  depends_on = [aws_wafv2_ip_set.all_office_allowed_ip_set, aws_wafv2_ip_set.spain_office_allowed_ip_set]

  count       = var.enable_waf ? 1 : 0
  name        = "${var.environment}-shared-waf"
  description = "WAF Web ACL for the ${var.environment} services"
  scope       = "REGIONAL"

  default_action {
    block {}  # Block all requests by default
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "${var.environment}-Shared-WAFAclMetrics"
    sampled_requests_enabled   = true
  }

  # Rule for domains that work for all allowed IPs
  dynamic "rule" {
    for_each = var.all_ip_domains

    content {
      name     = "${var.environment}-${replace(rule.value, ".", "-")}-AllowAllIPs"
      priority = index(var.all_ip_domains, rule.value)

      action {
        allow {}
      }

      statement {
        and_statement {
          statement {
            byte_match_statement {
              search_string = rule.value
              field_to_match {
                single_header {
                  name = "host"
                }
              }
              text_transformation {
                priority = 0
                type     = "NONE"
              }
              positional_constraint = "EXACTLY"
            }
          }
          statement {
            # Match the IP set for all offices
            ip_set_reference_statement {
              arn = aws_wafv2_ip_set.all_office_allowed_ip_set[0].arn
            }
          }
        }
      }

      visibility_config {
        cloudwatch_metrics_enabled = true
        metric_name                = "${var.environment}-${replace(rule.value, ".", "-")}-AllowAllIPs"
        sampled_requests_enabled   = true
      }
    }
  }

  # Rule for domains that work only for Spain IPs
  dynamic "rule" {
    for_each = var.spain_ip_domains

    content {
      name     = "${var.environment}-${replace(rule.value, ".", "-")}-AllowSpainIPs"
      priority = length(var.all_ip_domains) + index(var.spain_ip_domains, rule.value)

      action {
        allow {}
      }

      statement {
        and_statement {
          statement {
            byte_match_statement {
              search_string = rule.value
              field_to_match {
                single_header {
                  name = "host"
                }
              }
              text_transformation {
                priority = 0
                type     = "NONE"
              }
              positional_constraint = "EXACTLY"
            }
          }
          statement {
            # Match the IP set for Spain office
            ip_set_reference_statement {
              arn = aws_wafv2_ip_set.spain_office_allowed_ip_set[0].arn
            }
          }
        }
      }

      visibility_config {
        cloudwatch_metrics_enabled = true
        metric_name                = "${var.environment}-${replace(rule.value, ".", "-")}-AllowSpainIPs"
        sampled_requests_enabled   = true
      }
    }
  }
}

output "waf_web_acl_arn" {
  value = length(aws_wafv2_web_acl.shared_web_acl) > 0 ? aws_wafv2_web_acl.shared_web_acl[0].arn : ""
}

output "waf_web_acl_id" {
  value = length(aws_wafv2_web_acl.shared_web_acl) > 0 ? aws_wafv2_web_acl.shared_web_acl[0].id : ""
}
