provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ---------------------------------------------------------------------------
# Configurations of data.tencentcloud_teo_acceleration_domains_1216_03
# (DescribeAccelerationDomains, TEO v2022-09-01).
#
# Authoritative schema:
#   zone_id    string            Required
#   filters    list(object)      Optional  { name Required string,
#                                            values Required list(string),
#                                            fuzzy Optional bool }
#   order      string            Optional
#   direction  string            Optional
#   match      string            Optional
#   id         string            Computed (random token)
#   acceleration_domains list(object) Computed
#     zone_id, domain_name, domain_status, cname, ipv6_status,
#     identification_status,
#     ownership_verification[{dns_verification[{subdomain, record_type,
#                             record_value}], file_verification[{path,
#                             content}], ns_verification[{name_servers}]}],
#     origin_detail[{origin_type, origin, backup_origin, origin_group_name,
#                    back_origin_group_name, private_access,
#                    private_parameters[{name, value}], host_header,
#                    vodeo_sub_app_id, vodeo_distribution_range,
#                    vodeo_bucket_id, vod_origin_scope, vod_bucket_id}],
#     origin_protocol, http_origin_port, https_origin_port,
#     certificate[{mode, list[{cert_id, alias, type, expire_time,
#                              deploy_time, sign_algo, status}],
#                  client_cert_info[{switch, cert_infos[...]}],
#                  upstream_cert_info[{upstream_mutual_tls[{switch,
#                                            cert_infos[...]}],
#                            upstream_certificate_verify[{verification_mode,
#                                            custom_ca_certs[...]}]}]}],
#     created_on, modified_on,
#     compliance_restrictions[{reason, region}]
# ---------------------------------------------------------------------------

# Minimal configuration: only the Required zone_id, all Optional omitted.
data "tencentcloud_teo_acceleration_domains_1216_03" "minimal" {
  zone_id = "zone-mock1216-min"
}

# Full configuration mirroring the documented example plus sorting options.
data "tencentcloud_teo_acceleration_domains_1216_03" "full" {
  zone_id = "zone-mock1216"

  filters = [
    {
      name   = "domain-name"
      values = ["mock1216.example.com"]
      fuzzy  = false
    },
  ]

  order     = "created_on"
  direction = "desc"
  match     = "any"
}

# Query inputs wired through variables.
data "tencentcloud_teo_acceleration_domains_1216_03" "from_vars" {
  zone_id = var.zone_id
  filters = var.filters
}

output "minimal_domain_count" {
  value = length(data.tencentcloud_teo_acceleration_domains_1216_03.minimal.acceleration_domains)
}

output "full_domain_name_projection" {
  value = [
    for d in data.tencentcloud_teo_acceleration_domains_1216_03.full.acceleration_domains :
    d.domain_name
  ]
}

output "full_domain_status_projection" {
  value = [
    for d in data.tencentcloud_teo_acceleration_domains_1216_03.full.acceleration_domains :
    d.domain_status
  ]
}

output "full_domain_nested_projections" {
  value = flatten([
    for d in data.tencentcloud_teo_acceleration_domains_1216_03.full.acceleration_domains : [
      for r in d.compliance_restrictions : {
        domain_name = d.domain_name
        reason      = r.reason
        region      = r.region
      }
    ]
  ])
}

output "from_vars_filter_values" {
  value = data.tencentcloud_teo_acceleration_domains_1216_03.from_vars.filters[0].values
}

output "from_vars_zone_id" {
  value = data.tencentcloud_teo_acceleration_domains_1216_03.from_vars.zone_id
}
