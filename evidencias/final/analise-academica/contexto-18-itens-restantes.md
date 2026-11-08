# Revisão técnica dos 18 itens restantes

Trechos candidatos extraídos para análise semântica.
Não constituem evidência de conformidade PCI DSS.

## Item 01

**Requisito:** 1.2.5 / 1.3.1 / 1.4.2

**Tema:** Serviços/portas aprovados; entrada restrita

### `modules/edge/alb.tf`

Linhas 6–12:

```hcl
   6: ###############################################################################
   7:
   8: # ----------------------------- Security groups -------------------------------
   9: resource "aws_security_group" "public_alb" {
  10:   name        = "${var.name}-alb-public-sg"
  11:   description = "ALB publico: somente HTTPS 443 da internet"
  12:   vpc_id      = var.vpc_id
```

Linhas 18–24:

```hcl
  18:   }
  19: }
  20:
  21: resource "aws_vpc_security_group_ingress_rule" "public_alb_https_v4" {
  22:   security_group_id = aws_security_group.public_alb.id
  23:   description       = "HTTPS da internet (IPv4)"
  24:   ip_protocol       = "tcp"
```

Linhas 27–33:

```hcl
  27:   cidr_ipv4         = "0.0.0.0/0"
  28: }
  29:
  30: resource "aws_vpc_security_group_ingress_rule" "public_alb_https_v6" {
  31:   security_group_id = aws_security_group.public_alb.id
  32:   description       = "HTTPS da internet (IPv6)"
  33:   ip_protocol       = "tcp"
```

Linhas 36–42:

```hcl
  36:   cidr_ipv6         = "::/0"
  37: }
  38:
  39: resource "aws_security_group" "internal_alb" {
  40:   name        = "${var.name}-alb-internal-sg"
  41:   description = "ALB interno: HTTPS somente dos CIDRs administrativos"
  42:   vpc_id      = var.vpc_id
```

Linhas 48–54:

```hcl
  48:   }
  49: }
  50:
  51: resource "aws_vpc_security_group_ingress_rule" "internal_alb_https" {
  52:   for_each = toset(var.admin_cidrs)
  53:
  54:   security_group_id = aws_security_group.internal_alb.id
```

Linhas 63–73:

```hcl
  63: # referenciando o SG de cada serviço (menor privilégio, sem 0.0.0.0/0).
  64:
  65: # ----------------------------- Bucket de access logs -------------------------
  66: data "aws_elb_service_account" "this" {}
  67:
  68: resource "aws_s3_bucket" "alb_logs" {
  69:   #checkov:skip=CKV_AWS_145:Access logs de ALB so suportam SSE-S3 (AES256); SSE-KMS nao e aceito pelo servico (ver docs/LIMITATIONS.md).
  70:   #checkov:skip=CKV_AWS_18:Bucket de logs; logging de acesso recursivo nao se aplica.
  71:   #checkov:skip=CKV_AWS_144:Replicacao cross-region fora do escopo do laboratorio.
  72:   #checkov:skip=CKV2_AWS_62:Notificacoes de evento nao necessarias.
  73:   count = var.enable_access_logs ? 1 : 0
```

Linhas 77–83:

```hcl
  77:   tags = merge(var.tags, { Name = "${var.name}-alb-logs", Purpose = "alb-access-logs" })
  78: }
  79:
  80: resource "aws_s3_bucket_ownership_controls" "alb_logs" {
  81:   count = var.enable_access_logs ? 1 : 0
  82:
  83:   bucket = aws_s3_bucket.alb_logs[0].id
```

Linhas 87–93:

```hcl
  87:   }
  88: }
  89:
  90: resource "aws_s3_bucket_public_access_block" "alb_logs" {
  91:   count = var.enable_access_logs ? 1 : 0
  92:
  93:   bucket                  = aws_s3_bucket.alb_logs[0].id
```

Linhas 97–103:

```hcl
  97:   restrict_public_buckets = true
  98: }
  99:
 100: resource "aws_s3_bucket_versioning" "alb_logs" {
 101:   count = var.enable_access_logs ? 1 : 0
 102:
 103:   bucket = aws_s3_bucket.alb_logs[0].id
```

Linhas 107–113:

```hcl
 107:   }
 108: }
 109:
 110: resource "aws_s3_bucket_server_side_encryption_configuration" "alb_logs" {
 111:   count = var.enable_access_logs ? 1 : 0
 112:
 113:   bucket = aws_s3_bucket.alb_logs[0].id
```

Linhas 119–125:

```hcl
 119:   }
 120: }
 121:
 122: resource "aws_s3_bucket_lifecycle_configuration" "alb_logs" {
 123:   count = var.enable_access_logs ? 1 : 0
 124:
 125:   bucket = aws_s3_bucket.alb_logs[0].id
```

Linhas 151–157:

```hcl
 151:   depends_on = [aws_s3_bucket_versioning.alb_logs]
 152: }
 153:
 154: data "aws_iam_policy_document" "alb_logs" {
 155:   count = var.enable_access_logs ? 1 : 0
 156:
 157:   statement {
```

Linhas 197–203:

```hcl
 197:   }
 198: }
 199:
 200: resource "aws_s3_bucket_policy" "alb_logs" {
 201:   count = var.enable_access_logs ? 1 : 0
 202:
 203:   bucket = aws_s3_bucket.alb_logs[0].id
```

Linhas 207–213:

```hcl
 207: }
 208:
 209: # ----------------------------- Load balancers --------------------------------
 210: resource "aws_lb" "public" {
 211:   name               = "${var.name}-public"
 212:   load_balancer_type = "application"
 213:   internal           = false
```

Linhas 233–239:

```hcl
 233:   depends_on = [aws_s3_bucket_policy.alb_logs]
 234: }
 235:
 236: resource "aws_lb" "internal" {
 237:   name               = "${var.name}-internal"
 238:   load_balancer_type = "application"
 239:   internal           = true
```

Linhas 260–266:

```hcl
 260: }
 261:
 262: # Somente HTTPS. Nao ha listener 80: reduz superficie e evita regra 0.0.0.0/0 na porta 80.
 263: resource "aws_lb_listener" "public_https" {
 264:   load_balancer_arn = aws_lb.public.arn
 265:   port              = 443
 266:   protocol          = "HTTPS"
```

Linhas 278–284:

```hcl
 278:   }
 279: }
 280:
 281: resource "aws_lb_listener" "internal_https" {
 282:   load_balancer_arn = aws_lb.internal.arn
 283:   port              = 443
 284:   protocol          = "HTTPS"
```

### `modules/network/main.tf`

Linhas 21–27:

```hcl
  21:   }
  22: }
  23:
  24: resource "aws_vpc" "this" {
  25:   cidr_block           = var.vpc_cidr
  26:   enable_dns_support   = true
  27:   enable_dns_hostnames = true
```

Linhas 30–49:

```hcl
  30: }
  31:
  32: # O security group default da VPC fica SEM regras (PCI DSS 1.2.5 / CIS)
  33: resource "aws_default_security_group" "this" {
  34:   vpc_id = aws_vpc.this.id
  35:
  36:   tags = merge(var.tags, { Name = "${var.name}-default-sg-locked" })
  37: }
  38:
  39: resource "aws_internet_gateway" "this" {
  40:   vpc_id = aws_vpc.this.id
  41:
  42:   tags = merge(var.tags, { Name = "${var.name}-igw" })
  43: }
  44:
  45: # ----------------------------- Subnets ---------------------------------------
  46: resource "aws_subnet" "public" {
  47:   count = local.az_count
  48:
  49:   vpc_id                  = aws_vpc.this.id
```

Linhas 54–60:

```hcl
  54:   tags = merge(var.tags, { Name = "${var.name}-public-${var.azs[count.index]}", Tier = "public" })
  55: }
  56:
  57: resource "aws_subnet" "app" {
  58:   count = local.az_count
  59:
  60:   vpc_id                  = aws_vpc.this.id
```

Linhas 65–71:

```hcl
  65:   tags = merge(var.tags, { Name = "${var.name}-app-${var.azs[count.index]}", Tier = "app" })
  66: }
  67:
  68: resource "aws_subnet" "data" {
  69:   count = local.az_count
  70:
  71:   vpc_id                  = aws_vpc.this.id
```

Linhas 77–90:

```hcl
  77: }
  78:
  79: # ----------------------------- NAT -------------------------------------------
  80: resource "aws_eip" "nat" {
  81:   count  = local.nat_count
  82:   domain = "vpc"
  83:
  84:   tags = merge(var.tags, { Name = "${var.name}-nat-eip-${count.index}" })
  85: }
  86:
  87: resource "aws_nat_gateway" "this" {
  88:   count = local.nat_count
  89:
  90:   allocation_id = aws_eip.nat[count.index].id
```

Linhas 95–113:

```hcl
  95: }
  96:
  97: # ----------------------------- Route tables ----------------------------------
  98: resource "aws_route_table" "public" {
  99:   vpc_id = aws_vpc.this.id
 100:
 101:   tags = merge(var.tags, { Name = "${var.name}-rt-public" })
 102: }
 103:
 104: resource "aws_route" "public_internet" {
 105:   route_table_id         = aws_route_table.public.id
 106:   destination_cidr_block = "0.0.0.0/0"
 107:   gateway_id             = aws_internet_gateway.this.id
 108: }
 109:
 110: resource "aws_route_table_association" "public" {
 111:   count = local.az_count
 112:
 113:   subnet_id      = aws_subnet.public[count.index].id
```

Linhas 115–128:

```hcl
 115: }
 116:
 117: # Uma route table de app por AZ: cada AZ sai pelo seu próprio NAT (se nat_per_az)
 118: resource "aws_route_table" "app" {
 119:   count  = local.az_count
 120:   vpc_id = aws_vpc.this.id
 121:
 122:   tags = merge(var.tags, { Name = "${var.name}-rt-app-${var.azs[count.index]}" })
 123: }
 124:
 125: resource "aws_route" "app_nat" {
 126:   count = local.az_count
 127:
 128:   route_table_id         = aws_route_table.app[count.index].id
```

Linhas 130–136:

```hcl
 130:   nat_gateway_id         = aws_nat_gateway.this[var.nat_per_az ? count.index : 0].id
 131: }
 132:
 133: resource "aws_route_table_association" "app" {
 134:   count = local.az_count
 135:
 136:   subnet_id      = aws_subnet.app[count.index].id
```

Linhas 138–150:

```hcl
 138: }
 139:
 140: # Camada de dados: route table SEM rota default (isolada)
 141: resource "aws_route_table" "data" {
 142:   vpc_id = aws_vpc.this.id
 143:
 144:   tags = merge(var.tags, { Name = "${var.name}-rt-data-isolated" })
 145: }
 146:
 147: resource "aws_route_table_association" "data" {
 148:   count = local.az_count
 149:
 150:   subnet_id      = aws_subnet.data[count.index].id
```

Linhas 152–158:

```hcl
 152: }
 153:
 154: # ----------------------------- NACL da camada de dados -----------------------
 155: resource "aws_network_acl" "data" {
 156:   count = var.enable_data_tier_nacl ? 1 : 0
 157:
 158:   vpc_id     = aws_vpc.this.id
```

Linhas 161–167:

```hcl
 161:   tags = merge(var.tags, { Name = "${var.name}-nacl-data" })
 162: }
 163:
 164: resource "aws_network_acl_rule" "data_in_from_app" {
 165:   for_each = var.enable_data_tier_nacl ? local.nacl_ingress_app : {}
 166:
 167:   network_acl_id = aws_network_acl.data[0].id
```

Linhas 174–180:

```hcl
 174:   to_port        = each.value.port
 175: }
 176:
 177: resource "aws_network_acl_rule" "data_out_to_app" {
 178:   count = var.enable_data_tier_nacl ? local.az_count : 0
 179:
 180:   network_acl_id = aws_network_acl.data[0].id
```

Linhas 214–220:

```hcl
 214:   }
 215: }
 216:
 217: resource "aws_network_acl_rule" "data_in_intra_tier" {
 218:   for_each = var.enable_data_tier_nacl ? local.data_intra_tcp_rules : {}
 219:
 220:   network_acl_id = aws_network_acl.data[0].id
```

Linhas 227–233:

```hcl
 227:   to_port        = each.value.to
 228: }
 229:
 230: resource "aws_network_acl_rule" "data_out_intra_tier" {
 231:   for_each = var.enable_data_tier_nacl ? local.data_intra_tcp_rules : {}
 232:
 233:   network_acl_id = aws_network_acl.data[0].id
```

Linhas 241–257:

```hcl
 241: }
 242:
 243: # ----------------------------- Flow logs (PCI DSS 10.2.1) --------------------
 244: resource "aws_cloudwatch_log_group" "flow_logs" {
 245:   count = var.enable_flow_logs ? 1 : 0
 246:
 247:   name              = "/vpc/${var.name}/flow-logs"
 248:   retention_in_days = var.log_retention_days
 249:   kms_key_id        = var.kms_logs_key_arn
 250:
 251:   tags = var.tags
 252: }
 253:
 254: data "aws_iam_policy_document" "flow_logs_assume" {
 255:   statement {
 256:     effect  = "Allow"
 257:     actions = ["sts:AssumeRole"]
```

Linhas 263–269:

```hcl
 263:   }
 264: }
 265:
 266: data "aws_iam_policy_document" "flow_logs" {
 267:   count = var.enable_flow_logs ? 1 : 0
 268:
 269:   statement {
```

Linhas 277–283:

```hcl
 277:   }
 278: }
 279:
 280: resource "aws_iam_role" "flow_logs" {
 281:   count = var.enable_flow_logs ? 1 : 0
 282:
 283:   name               = "${var.name}-vpc-flow-logs"
```

Linhas 286–292:

```hcl
 286:   tags = var.tags
 287: }
 288:
 289: resource "aws_iam_role_policy" "flow_logs" {
 290:   count = var.enable_flow_logs ? 1 : 0
 291:
 292:   name   = "write-flow-logs"
```

Linhas 294–300:

```hcl
 294:   policy = data.aws_iam_policy_document.flow_logs[0].json
 295: }
 296:
 297: resource "aws_flow_log" "this" {
 298:   count = var.enable_flow_logs ? 1 : 0
 299:
 300:   vpc_id                   = aws_vpc.this.id
```

Linhas 308–314:

```hcl
 308: }
 309:
 310: # ----------------------------- VPC endpoints ---------------------------------
 311: resource "aws_security_group" "endpoints" {
 312:   count = var.enable_vpc_endpoints ? 1 : 0
 313:
 314:   name        = "${var.name}-vpce-sg"
```

Linhas 322–328:

```hcl
 322:   }
 323: }
 324:
 325: resource "aws_vpc_security_group_ingress_rule" "endpoints_https" {
 326:   for_each = var.enable_vpc_endpoints ? toset(var.app_subnet_cidrs) : toset([])
 327:
 328:   security_group_id = aws_security_group.endpoints[0].id
```

Linhas 333–339:

```hcl
 333:   cidr_ipv4         = each.value
 334: }
 335:
 336: resource "aws_vpc_endpoint" "s3" {
 337:   count = var.enable_vpc_endpoints ? 1 : 0
 338:
 339:   vpc_id            = aws_vpc.this.id
```

Linhas 344–350:

```hcl
 344:   tags = merge(var.tags, { Name = "${var.name}-vpce-s3" })
 345: }
 346:
 347: resource "aws_vpc_endpoint" "interface" {
 348:   for_each = var.enable_vpc_endpoints ? toset(["ecr.api", "ecr.dkr", "logs", "secretsmanager"]) : toset([])
 349:
 350:   vpc_id              = aws_vpc.this.id
```

## Item 02

**Requisito:** 1.3.2

**Tema:** Saída restrita

### `modules/network/main.tf`

Linhas 21–27:

```hcl
  21:   }
  22: }
  23:
  24: resource "aws_vpc" "this" {
  25:   cidr_block           = var.vpc_cidr
  26:   enable_dns_support   = true
  27:   enable_dns_hostnames = true
```

Linhas 30–49:

```hcl
  30: }
  31:
  32: # O security group default da VPC fica SEM regras (PCI DSS 1.2.5 / CIS)
  33: resource "aws_default_security_group" "this" {
  34:   vpc_id = aws_vpc.this.id
  35:
  36:   tags = merge(var.tags, { Name = "${var.name}-default-sg-locked" })
  37: }
  38:
  39: resource "aws_internet_gateway" "this" {
  40:   vpc_id = aws_vpc.this.id
  41:
  42:   tags = merge(var.tags, { Name = "${var.name}-igw" })
  43: }
  44:
  45: # ----------------------------- Subnets ---------------------------------------
  46: resource "aws_subnet" "public" {
  47:   count = local.az_count
  48:
  49:   vpc_id                  = aws_vpc.this.id
```

Linhas 54–60:

```hcl
  54:   tags = merge(var.tags, { Name = "${var.name}-public-${var.azs[count.index]}", Tier = "public" })
  55: }
  56:
  57: resource "aws_subnet" "app" {
  58:   count = local.az_count
  59:
  60:   vpc_id                  = aws_vpc.this.id
```

Linhas 65–71:

```hcl
  65:   tags = merge(var.tags, { Name = "${var.name}-app-${var.azs[count.index]}", Tier = "app" })
  66: }
  67:
  68: resource "aws_subnet" "data" {
  69:   count = local.az_count
  70:
  71:   vpc_id                  = aws_vpc.this.id
```

Linhas 77–90:

```hcl
  77: }
  78:
  79: # ----------------------------- NAT -------------------------------------------
  80: resource "aws_eip" "nat" {
  81:   count  = local.nat_count
  82:   domain = "vpc"
  83:
  84:   tags = merge(var.tags, { Name = "${var.name}-nat-eip-${count.index}" })
  85: }
  86:
  87: resource "aws_nat_gateway" "this" {
  88:   count = local.nat_count
  89:
  90:   allocation_id = aws_eip.nat[count.index].id
```

Linhas 95–113:

```hcl
  95: }
  96:
  97: # ----------------------------- Route tables ----------------------------------
  98: resource "aws_route_table" "public" {
  99:   vpc_id = aws_vpc.this.id
 100:
 101:   tags = merge(var.tags, { Name = "${var.name}-rt-public" })
 102: }
 103:
 104: resource "aws_route" "public_internet" {
 105:   route_table_id         = aws_route_table.public.id
 106:   destination_cidr_block = "0.0.0.0/0"
 107:   gateway_id             = aws_internet_gateway.this.id
 108: }
 109:
 110: resource "aws_route_table_association" "public" {
 111:   count = local.az_count
 112:
 113:   subnet_id      = aws_subnet.public[count.index].id
```

Linhas 115–128:

```hcl
 115: }
 116:
 117: # Uma route table de app por AZ: cada AZ sai pelo seu próprio NAT (se nat_per_az)
 118: resource "aws_route_table" "app" {
 119:   count  = local.az_count
 120:   vpc_id = aws_vpc.this.id
 121:
 122:   tags = merge(var.tags, { Name = "${var.name}-rt-app-${var.azs[count.index]}" })
 123: }
 124:
 125: resource "aws_route" "app_nat" {
 126:   count = local.az_count
 127:
 128:   route_table_id         = aws_route_table.app[count.index].id
```

Linhas 130–136:

```hcl
 130:   nat_gateway_id         = aws_nat_gateway.this[var.nat_per_az ? count.index : 0].id
 131: }
 132:
 133: resource "aws_route_table_association" "app" {
 134:   count = local.az_count
 135:
 136:   subnet_id      = aws_subnet.app[count.index].id
```

Linhas 138–150:

```hcl
 138: }
 139:
 140: # Camada de dados: route table SEM rota default (isolada)
 141: resource "aws_route_table" "data" {
 142:   vpc_id = aws_vpc.this.id
 143:
 144:   tags = merge(var.tags, { Name = "${var.name}-rt-data-isolated" })
 145: }
 146:
 147: resource "aws_route_table_association" "data" {
 148:   count = local.az_count
 149:
 150:   subnet_id      = aws_subnet.data[count.index].id
```

Linhas 152–158:

```hcl
 152: }
 153:
 154: # ----------------------------- NACL da camada de dados -----------------------
 155: resource "aws_network_acl" "data" {
 156:   count = var.enable_data_tier_nacl ? 1 : 0
 157:
 158:   vpc_id     = aws_vpc.this.id
```

Linhas 161–167:

```hcl
 161:   tags = merge(var.tags, { Name = "${var.name}-nacl-data" })
 162: }
 163:
 164: resource "aws_network_acl_rule" "data_in_from_app" {
 165:   for_each = var.enable_data_tier_nacl ? local.nacl_ingress_app : {}
 166:
 167:   network_acl_id = aws_network_acl.data[0].id
```

Linhas 174–180:

```hcl
 174:   to_port        = each.value.port
 175: }
 176:
 177: resource "aws_network_acl_rule" "data_out_to_app" {
 178:   count = var.enable_data_tier_nacl ? local.az_count : 0
 179:
 180:   network_acl_id = aws_network_acl.data[0].id
```

Linhas 214–220:

```hcl
 214:   }
 215: }
 216:
 217: resource "aws_network_acl_rule" "data_in_intra_tier" {
 218:   for_each = var.enable_data_tier_nacl ? local.data_intra_tcp_rules : {}
 219:
 220:   network_acl_id = aws_network_acl.data[0].id
```

Linhas 227–233:

```hcl
 227:   to_port        = each.value.to
 228: }
 229:
 230: resource "aws_network_acl_rule" "data_out_intra_tier" {
 231:   for_each = var.enable_data_tier_nacl ? local.data_intra_tcp_rules : {}
 232:
 233:   network_acl_id = aws_network_acl.data[0].id
```

Linhas 241–257:

```hcl
 241: }
 242:
 243: # ----------------------------- Flow logs (PCI DSS 10.2.1) --------------------
 244: resource "aws_cloudwatch_log_group" "flow_logs" {
 245:   count = var.enable_flow_logs ? 1 : 0
 246:
 247:   name              = "/vpc/${var.name}/flow-logs"
 248:   retention_in_days = var.log_retention_days
 249:   kms_key_id        = var.kms_logs_key_arn
 250:
 251:   tags = var.tags
 252: }
 253:
 254: data "aws_iam_policy_document" "flow_logs_assume" {
 255:   statement {
 256:     effect  = "Allow"
 257:     actions = ["sts:AssumeRole"]
```

Linhas 263–269:

```hcl
 263:   }
 264: }
 265:
 266: data "aws_iam_policy_document" "flow_logs" {
 267:   count = var.enable_flow_logs ? 1 : 0
 268:
 269:   statement {
```

Linhas 277–283:

```hcl
 277:   }
 278: }
 279:
 280: resource "aws_iam_role" "flow_logs" {
 281:   count = var.enable_flow_logs ? 1 : 0
 282:
 283:   name               = "${var.name}-vpc-flow-logs"
```

Linhas 286–292:

```hcl
 286:   tags = var.tags
 287: }
 288:
 289: resource "aws_iam_role_policy" "flow_logs" {
 290:   count = var.enable_flow_logs ? 1 : 0
 291:
 292:   name   = "write-flow-logs"
```

Linhas 294–300:

```hcl
 294:   policy = data.aws_iam_policy_document.flow_logs[0].json
 295: }
 296:
 297: resource "aws_flow_log" "this" {
 298:   count = var.enable_flow_logs ? 1 : 0
 299:
 300:   vpc_id                   = aws_vpc.this.id
```

Linhas 308–314:

```hcl
 308: }
 309:
 310: # ----------------------------- VPC endpoints ---------------------------------
 311: resource "aws_security_group" "endpoints" {
 312:   count = var.enable_vpc_endpoints ? 1 : 0
 313:
 314:   name        = "${var.name}-vpce-sg"
```

Linhas 322–328:

```hcl
 322:   }
 323: }
 324:
 325: resource "aws_vpc_security_group_ingress_rule" "endpoints_https" {
 326:   for_each = var.enable_vpc_endpoints ? toset(var.app_subnet_cidrs) : toset([])
 327:
 328:   security_group_id = aws_security_group.endpoints[0].id
```

Linhas 333–339:

```hcl
 333:   cidr_ipv4         = each.value
 334: }
 335:
 336: resource "aws_vpc_endpoint" "s3" {
 337:   count = var.enable_vpc_endpoints ? 1 : 0
 338:
 339:   vpc_id            = aws_vpc.this.id
```

Linhas 344–350:

```hcl
 344:   tags = merge(var.tags, { Name = "${var.name}-vpce-s3" })
 345: }
 346:
 347: resource "aws_vpc_endpoint" "interface" {
 348:   for_each = var.enable_vpc_endpoints ? toset(["ecr.api", "ecr.dkr", "logs", "secretsmanager"]) : toset([])
 349:
 350:   vpc_id              = aws_vpc.this.id
```

### `modules/workload/services.tf`

Linhas 2–19:

```hcl
   2: # Serviços ECS Fargate (um conjunto de recursos por item de var.services)
   3: ###############################################################################
   4:
   5: resource "aws_cloudwatch_log_group" "svc" {
   6:   for_each = var.services
   7:
   8:   name              = "/ecs/${var.name}/${each.key}"
   9:   retention_in_days = var.log_retention_days
  10:   kms_key_id        = var.kms_logs_key_arn
  11:
  12:   tags = var.tags
  13: }
  14:
  15: # ----------------------------- Security groups -------------------------------
  16: resource "aws_security_group" "svc" {
  17:   for_each = var.services
  18:
  19:   name        = "${var.name}-${each.key}-sg"
```

Linhas 27–33:

```hcl
  27:   }
  28: }
  29:
  30: resource "aws_vpc_security_group_ingress_rule" "svc_from_alb" {
  31:   for_each = var.services
  32:
  33:   security_group_id            = aws_security_group.svc[each.key].id
```

Linhas 39–45:

```hcl
  39: }
  40:
  41: # ALB -> tarefa (egress do SG do ALB restrito ao SG do serviço)
  42: resource "aws_vpc_security_group_egress_rule" "alb_to_svc" {
  43:   for_each = var.services
  44:
  45:   security_group_id            = local.service_alb[each.key].sg_id
```

Linhas 51–57:

```hcl
  51: }
  52:
  53: # Tarefa -> RDS / Redis (e as regras de entrada correspondentes nos SGs de dados)
  54: resource "aws_vpc_security_group_egress_rule" "svc_to_rds" {
  55:   for_each = local.services_with_db
  56:
  57:   security_group_id            = aws_security_group.svc[each.key].id
```

Linhas 62–68:

```hcl
  62:   referenced_security_group_id = var.rds_security_group_id
  63: }
  64:
  65: resource "aws_vpc_security_group_ingress_rule" "rds_from_svc" {
  66:   for_each = local.services_with_db
  67:
  68:   security_group_id            = var.rds_security_group_id
```

Linhas 73–79:

```hcl
  73:   referenced_security_group_id = aws_security_group.svc[each.key].id
  74: }
  75:
  76: resource "aws_vpc_security_group_egress_rule" "svc_to_redis" {
  77:   for_each = local.services_with_redis
  78:
  79:   security_group_id            = aws_security_group.svc[each.key].id
```

Linhas 84–90:

```hcl
  84:   referenced_security_group_id = var.redis_security_group_id
  85: }
  86:
  87: resource "aws_vpc_security_group_ingress_rule" "redis_from_svc" {
  88:   for_each = local.services_with_redis
  89:
  90:   security_group_id            = var.redis_security_group_id
```

Linhas 97–103:

```hcl
  97:
  98: # HTTPS de saída: VPC (endpoints) + destinos permitidos (NAT). Em CDE real, restrinja
  99: # egress_allowed_cidrs aos adquirentes/APIs necessários (PCI DSS 1.3.2).
 100: resource "aws_vpc_security_group_egress_rule" "svc_https_vpc" {
 101:   for_each = var.services
 102:
 103:   security_group_id = aws_security_group.svc[each.key].id
```

Linhas 109–115:

```hcl
 109: }
 110:
 111: # HTTPS para S3 usando prefix list gerenciada pela AWS
 112: resource "aws_vpc_security_group_egress_rule" "svc_https_s3" {
 113:   for_each = var.enable_s3_endpoint_egress ? var.services : {}
 114:
 115:   security_group_id = aws_security_group.svc[each.key].id
```

Linhas 120–126:

```hcl
 120:   prefix_list_id    = var.s3_prefix_list_id
 121: }
 122:
 123: resource "aws_vpc_security_group_egress_rule" "svc_https_allowed" {
 124:   for_each = {
 125:     for pair in setproduct(keys(var.services), var.egress_allowed_cidrs) :
 126:     "${pair[0]}|${pair[1]}" => { svc = pair[0], cidr = pair[1] }
```

Linhas 135–141:

```hcl
 135: }
 136:
 137: # ----------------------------- Task definition -------------------------------
 138: resource "aws_ecs_task_definition" "svc" {
 139:   for_each = var.services
 140:
 141:   family                   = "${var.name}-${each.key}"
```

Linhas 198–205:

```hcl
 198: }
 199:
 200: # ----------------------------- Target group + roteamento ---------------------
 201: resource "aws_lb_target_group" "svc" {
 202:   #checkov:skip=CKV_AWS_378:ALB->tarefa em HTTP dentro da VPC (subnets privadas). TLS fim-a-fim exige certificado na aplicacao; residual documentado em docs/LIMITATIONS.md.
 203:   for_each = var.services
 204:
 205:   name                 = substr("${var.name}-${each.key}", 0, 32)
```

Linhas 225–231:

```hcl
 225:   }
 226: }
 227:
 228: resource "aws_lb_listener_rule" "svc" {
 229:   for_each = var.services
 230:
 231:   listener_arn = local.service_alb[each.key].listener_arn
```

Linhas 243–249:

```hcl
 243:   }
 244: }
 245:
 246: resource "aws_route53_record" "svc" {
 247:   for_each = var.services
 248:
 249:   zone_id = var.route53_zone_id
```

Linhas 258–264:

```hcl
 258: }
 259:
 260: # ----------------------------- Service ---------------------------------------
 261: resource "aws_ecs_service" "svc" {
 262:   for_each = var.services
 263:
 264:   name                               = "${var.name}-${each.key}"
```

Linhas 302–308:

```hcl
 302: }
 303:
 304: # ----------------------------- Autoscaling (Reliability) ---------------------
 305: resource "aws_appautoscaling_target" "svc" {
 306:   for_each = local.autoscaled
 307:
 308:   service_namespace  = "ecs"
```

Linhas 312–318:

```hcl
 312:   max_capacity       = each.value.desired_count * var.autoscaling_max_multiplier
 313: }
 314:
 315: resource "aws_appautoscaling_policy" "cpu" {
 316:   for_each = local.autoscaled
 317:
 318:   name               = "${var.name}-${each.key}-cpu"
```

## Item 03

**Requisito:** 1.4.1

**Tema:** Segmentação entre redes confiáveis e não confiáveis

### `modules/network/main.tf`

Linhas 21–27:

```hcl
  21:   }
  22: }
  23:
  24: resource "aws_vpc" "this" {
  25:   cidr_block           = var.vpc_cidr
  26:   enable_dns_support   = true
  27:   enable_dns_hostnames = true
```

Linhas 30–49:

```hcl
  30: }
  31:
  32: # O security group default da VPC fica SEM regras (PCI DSS 1.2.5 / CIS)
  33: resource "aws_default_security_group" "this" {
  34:   vpc_id = aws_vpc.this.id
  35:
  36:   tags = merge(var.tags, { Name = "${var.name}-default-sg-locked" })
  37: }
  38:
  39: resource "aws_internet_gateway" "this" {
  40:   vpc_id = aws_vpc.this.id
  41:
  42:   tags = merge(var.tags, { Name = "${var.name}-igw" })
  43: }
  44:
  45: # ----------------------------- Subnets ---------------------------------------
  46: resource "aws_subnet" "public" {
  47:   count = local.az_count
  48:
  49:   vpc_id                  = aws_vpc.this.id
```

Linhas 54–60:

```hcl
  54:   tags = merge(var.tags, { Name = "${var.name}-public-${var.azs[count.index]}", Tier = "public" })
  55: }
  56:
  57: resource "aws_subnet" "app" {
  58:   count = local.az_count
  59:
  60:   vpc_id                  = aws_vpc.this.id
```

Linhas 65–71:

```hcl
  65:   tags = merge(var.tags, { Name = "${var.name}-app-${var.azs[count.index]}", Tier = "app" })
  66: }
  67:
  68: resource "aws_subnet" "data" {
  69:   count = local.az_count
  70:
  71:   vpc_id                  = aws_vpc.this.id
```

Linhas 77–90:

```hcl
  77: }
  78:
  79: # ----------------------------- NAT -------------------------------------------
  80: resource "aws_eip" "nat" {
  81:   count  = local.nat_count
  82:   domain = "vpc"
  83:
  84:   tags = merge(var.tags, { Name = "${var.name}-nat-eip-${count.index}" })
  85: }
  86:
  87: resource "aws_nat_gateway" "this" {
  88:   count = local.nat_count
  89:
  90:   allocation_id = aws_eip.nat[count.index].id
```

Linhas 95–113:

```hcl
  95: }
  96:
  97: # ----------------------------- Route tables ----------------------------------
  98: resource "aws_route_table" "public" {
  99:   vpc_id = aws_vpc.this.id
 100:
 101:   tags = merge(var.tags, { Name = "${var.name}-rt-public" })
 102: }
 103:
 104: resource "aws_route" "public_internet" {
 105:   route_table_id         = aws_route_table.public.id
 106:   destination_cidr_block = "0.0.0.0/0"
 107:   gateway_id             = aws_internet_gateway.this.id
 108: }
 109:
 110: resource "aws_route_table_association" "public" {
 111:   count = local.az_count
 112:
 113:   subnet_id      = aws_subnet.public[count.index].id
```

Linhas 115–128:

```hcl
 115: }
 116:
 117: # Uma route table de app por AZ: cada AZ sai pelo seu próprio NAT (se nat_per_az)
 118: resource "aws_route_table" "app" {
 119:   count  = local.az_count
 120:   vpc_id = aws_vpc.this.id
 121:
 122:   tags = merge(var.tags, { Name = "${var.name}-rt-app-${var.azs[count.index]}" })
 123: }
 124:
 125: resource "aws_route" "app_nat" {
 126:   count = local.az_count
 127:
 128:   route_table_id         = aws_route_table.app[count.index].id
```

Linhas 130–136:

```hcl
 130:   nat_gateway_id         = aws_nat_gateway.this[var.nat_per_az ? count.index : 0].id
 131: }
 132:
 133: resource "aws_route_table_association" "app" {
 134:   count = local.az_count
 135:
 136:   subnet_id      = aws_subnet.app[count.index].id
```

Linhas 138–150:

```hcl
 138: }
 139:
 140: # Camada de dados: route table SEM rota default (isolada)
 141: resource "aws_route_table" "data" {
 142:   vpc_id = aws_vpc.this.id
 143:
 144:   tags = merge(var.tags, { Name = "${var.name}-rt-data-isolated" })
 145: }
 146:
 147: resource "aws_route_table_association" "data" {
 148:   count = local.az_count
 149:
 150:   subnet_id      = aws_subnet.data[count.index].id
```

Linhas 152–158:

```hcl
 152: }
 153:
 154: # ----------------------------- NACL da camada de dados -----------------------
 155: resource "aws_network_acl" "data" {
 156:   count = var.enable_data_tier_nacl ? 1 : 0
 157:
 158:   vpc_id     = aws_vpc.this.id
```

Linhas 161–167:

```hcl
 161:   tags = merge(var.tags, { Name = "${var.name}-nacl-data" })
 162: }
 163:
 164: resource "aws_network_acl_rule" "data_in_from_app" {
 165:   for_each = var.enable_data_tier_nacl ? local.nacl_ingress_app : {}
 166:
 167:   network_acl_id = aws_network_acl.data[0].id
```

Linhas 174–180:

```hcl
 174:   to_port        = each.value.port
 175: }
 176:
 177: resource "aws_network_acl_rule" "data_out_to_app" {
 178:   count = var.enable_data_tier_nacl ? local.az_count : 0
 179:
 180:   network_acl_id = aws_network_acl.data[0].id
```

Linhas 214–220:

```hcl
 214:   }
 215: }
 216:
 217: resource "aws_network_acl_rule" "data_in_intra_tier" {
 218:   for_each = var.enable_data_tier_nacl ? local.data_intra_tcp_rules : {}
 219:
 220:   network_acl_id = aws_network_acl.data[0].id
```

Linhas 227–233:

```hcl
 227:   to_port        = each.value.to
 228: }
 229:
 230: resource "aws_network_acl_rule" "data_out_intra_tier" {
 231:   for_each = var.enable_data_tier_nacl ? local.data_intra_tcp_rules : {}
 232:
 233:   network_acl_id = aws_network_acl.data[0].id
```

Linhas 241–257:

```hcl
 241: }
 242:
 243: # ----------------------------- Flow logs (PCI DSS 10.2.1) --------------------
 244: resource "aws_cloudwatch_log_group" "flow_logs" {
 245:   count = var.enable_flow_logs ? 1 : 0
 246:
 247:   name              = "/vpc/${var.name}/flow-logs"
 248:   retention_in_days = var.log_retention_days
 249:   kms_key_id        = var.kms_logs_key_arn
 250:
 251:   tags = var.tags
 252: }
 253:
 254: data "aws_iam_policy_document" "flow_logs_assume" {
 255:   statement {
 256:     effect  = "Allow"
 257:     actions = ["sts:AssumeRole"]
```

Linhas 263–269:

```hcl
 263:   }
 264: }
 265:
 266: data "aws_iam_policy_document" "flow_logs" {
 267:   count = var.enable_flow_logs ? 1 : 0
 268:
 269:   statement {
```

Linhas 277–283:

```hcl
 277:   }
 278: }
 279:
 280: resource "aws_iam_role" "flow_logs" {
 281:   count = var.enable_flow_logs ? 1 : 0
 282:
 283:   name               = "${var.name}-vpc-flow-logs"
```

Linhas 286–292:

```hcl
 286:   tags = var.tags
 287: }
 288:
 289: resource "aws_iam_role_policy" "flow_logs" {
 290:   count = var.enable_flow_logs ? 1 : 0
 291:
 292:   name   = "write-flow-logs"
```

Linhas 294–300:

```hcl
 294:   policy = data.aws_iam_policy_document.flow_logs[0].json
 295: }
 296:
 297: resource "aws_flow_log" "this" {
 298:   count = var.enable_flow_logs ? 1 : 0
 299:
 300:   vpc_id                   = aws_vpc.this.id
```

Linhas 308–314:

```hcl
 308: }
 309:
 310: # ----------------------------- VPC endpoints ---------------------------------
 311: resource "aws_security_group" "endpoints" {
 312:   count = var.enable_vpc_endpoints ? 1 : 0
 313:
 314:   name        = "${var.name}-vpce-sg"
```

Linhas 322–328:

```hcl
 322:   }
 323: }
 324:
 325: resource "aws_vpc_security_group_ingress_rule" "endpoints_https" {
 326:   for_each = var.enable_vpc_endpoints ? toset(var.app_subnet_cidrs) : toset([])
 327:
 328:   security_group_id = aws_security_group.endpoints[0].id
```

Linhas 333–339:

```hcl
 333:   cidr_ipv4         = each.value
 334: }
 335:
 336: resource "aws_vpc_endpoint" "s3" {
 337:   count = var.enable_vpc_endpoints ? 1 : 0
 338:
 339:   vpc_id            = aws_vpc.this.id
```

Linhas 344–350:

```hcl
 344:   tags = merge(var.tags, { Name = "${var.name}-vpce-s3" })
 345: }
 346:
 347: resource "aws_vpc_endpoint" "interface" {
 348:   for_each = var.enable_vpc_endpoints ? toset(["ecr.api", "ecr.dkr", "logs", "secretsmanager"]) : toset([])
 349:
 350:   vpc_id              = aws_vpc.this.id
```

## Item 04

**Requisito:** 1.2.7

**Tema:** Revisão semestral de regras

### `docs/EXPERIMENT-PROTOCOL.md`

Linhas 14–20:

```hcl
  14: | Padronização | Nº de arquivos/recursos duplicados vs. legado; mesmo módulo reutilizado nos 3 cenários | `docs/LEGACY-ANALYSIS.md`, diff dos perfis |
  15: | Rastreabilidade | Commit, hash do perfil, versões das ferramentas, SHA-256 das saídas | `evidence/*/*/metadata.env`, `SHA256SUMS.txt` |
  16: | Redução de falhas | Nº de checks reprovados (Checkov/Trivy) por cenário; severidades Trivy | `evidence/comparison.csv`, `failed_checks_diff.csv` |
  17: | Evidências técnicas | Config rules, achados Security Hub PCI v4.0.1, GuardDuty, saídas `terraform test`/Conftest | `evidence/*/aws-*/`, `test.txt`, `conftest.json` |
  18: | Cobertura PCI | Requisitos com cobertura Total/Parcial/Nenhuma | `docs/PCI-DSS-MAPPING.md` |
  19:
  20: ## Procedimento (por cenário)
```

## Item 05

**Requisito:** 2.2.1 / 2.2.5

**Tema:** Padrões de configuração, só serviços necessários

### `modules/security-baseline/account.tf`

Linhas 3–9:

```hcl
   3: ###############################################################################
   4:
   5: # PCI DSS 8.3.6 (12+ caracteres) e 8.3.9 (troca a cada 90 dias se só senha)
   6: resource "aws_iam_account_password_policy" "this" {
   7:   count = var.enable_account_hardening ? 1 : 0
   8:
   9:   minimum_password_length        = 14
```

Linhas 16–22:

```hcl
  16:   password_reuse_prevention      = 24
  17: }
  18:
  19: resource "aws_s3_account_public_access_block" "this" {
  20:   count = var.enable_account_hardening ? 1 : 0
  21:
  22:   block_public_acls       = true
```

Linhas 25–44:

```hcl
  25:   restrict_public_buckets = true
  26: }
  27:
  28: resource "aws_ebs_encryption_by_default" "this" {
  29:   count = var.enable_account_hardening ? 1 : 0
  30:
  31:   enabled = true
  32: }
  33:
  34: resource "aws_ebs_default_kms_key" "this" {
  35:   count = var.enable_account_hardening && var.create_cmk ? 1 : 0
  36:
  37:   key_arn    = aws_kms_key.this["data"].arn
  38:   depends_on = [aws_ebs_encryption_by_default.this]
  39: }
  40:
  41: resource "aws_accessanalyzer_analyzer" "this" {
  42:   count = var.enable_access_analyzer ? 1 : 0
  43:
  44:   analyzer_name = "${var.name}-account-analyzer"
```

### `modules/workload/services.tf`

Linhas 2–19:

```hcl
   2: # Serviços ECS Fargate (um conjunto de recursos por item de var.services)
   3: ###############################################################################
   4:
   5: resource "aws_cloudwatch_log_group" "svc" {
   6:   for_each = var.services
   7:
   8:   name              = "/ecs/${var.name}/${each.key}"
   9:   retention_in_days = var.log_retention_days
  10:   kms_key_id        = var.kms_logs_key_arn
  11:
  12:   tags = var.tags
  13: }
  14:
  15: # ----------------------------- Security groups -------------------------------
  16: resource "aws_security_group" "svc" {
  17:   for_each = var.services
  18:
  19:   name        = "${var.name}-${each.key}-sg"
```

Linhas 27–33:

```hcl
  27:   }
  28: }
  29:
  30: resource "aws_vpc_security_group_ingress_rule" "svc_from_alb" {
  31:   for_each = var.services
  32:
  33:   security_group_id            = aws_security_group.svc[each.key].id
```

Linhas 39–45:

```hcl
  39: }
  40:
  41: # ALB -> tarefa (egress do SG do ALB restrito ao SG do serviço)
  42: resource "aws_vpc_security_group_egress_rule" "alb_to_svc" {
  43:   for_each = var.services
  44:
  45:   security_group_id            = local.service_alb[each.key].sg_id
```

Linhas 51–57:

```hcl
  51: }
  52:
  53: # Tarefa -> RDS / Redis (e as regras de entrada correspondentes nos SGs de dados)
  54: resource "aws_vpc_security_group_egress_rule" "svc_to_rds" {
  55:   for_each = local.services_with_db
  56:
  57:   security_group_id            = aws_security_group.svc[each.key].id
```

Linhas 62–68:

```hcl
  62:   referenced_security_group_id = var.rds_security_group_id
  63: }
  64:
  65: resource "aws_vpc_security_group_ingress_rule" "rds_from_svc" {
  66:   for_each = local.services_with_db
  67:
  68:   security_group_id            = var.rds_security_group_id
```

Linhas 73–79:

```hcl
  73:   referenced_security_group_id = aws_security_group.svc[each.key].id
  74: }
  75:
  76: resource "aws_vpc_security_group_egress_rule" "svc_to_redis" {
  77:   for_each = local.services_with_redis
  78:
  79:   security_group_id            = aws_security_group.svc[each.key].id
```

Linhas 84–90:

```hcl
  84:   referenced_security_group_id = var.redis_security_group_id
  85: }
  86:
  87: resource "aws_vpc_security_group_ingress_rule" "redis_from_svc" {
  88:   for_each = local.services_with_redis
  89:
  90:   security_group_id            = var.redis_security_group_id
```

Linhas 97–103:

```hcl
  97:
  98: # HTTPS de saída: VPC (endpoints) + destinos permitidos (NAT). Em CDE real, restrinja
  99: # egress_allowed_cidrs aos adquirentes/APIs necessários (PCI DSS 1.3.2).
 100: resource "aws_vpc_security_group_egress_rule" "svc_https_vpc" {
 101:   for_each = var.services
 102:
 103:   security_group_id = aws_security_group.svc[each.key].id
```

Linhas 109–115:

```hcl
 109: }
 110:
 111: # HTTPS para S3 usando prefix list gerenciada pela AWS
 112: resource "aws_vpc_security_group_egress_rule" "svc_https_s3" {
 113:   for_each = var.enable_s3_endpoint_egress ? var.services : {}
 114:
 115:   security_group_id = aws_security_group.svc[each.key].id
```

Linhas 120–126:

```hcl
 120:   prefix_list_id    = var.s3_prefix_list_id
 121: }
 122:
 123: resource "aws_vpc_security_group_egress_rule" "svc_https_allowed" {
 124:   for_each = {
 125:     for pair in setproduct(keys(var.services), var.egress_allowed_cidrs) :
 126:     "${pair[0]}|${pair[1]}" => { svc = pair[0], cidr = pair[1] }
```

Linhas 135–141:

```hcl
 135: }
 136:
 137: # ----------------------------- Task definition -------------------------------
 138: resource "aws_ecs_task_definition" "svc" {
 139:   for_each = var.services
 140:
 141:   family                   = "${var.name}-${each.key}"
```

Linhas 198–205:

```hcl
 198: }
 199:
 200: # ----------------------------- Target group + roteamento ---------------------
 201: resource "aws_lb_target_group" "svc" {
 202:   #checkov:skip=CKV_AWS_378:ALB->tarefa em HTTP dentro da VPC (subnets privadas). TLS fim-a-fim exige certificado na aplicacao; residual documentado em docs/LIMITATIONS.md.
 203:   for_each = var.services
 204:
 205:   name                 = substr("${var.name}-${each.key}", 0, 32)
```

Linhas 225–231:

```hcl
 225:   }
 226: }
 227:
 228: resource "aws_lb_listener_rule" "svc" {
 229:   for_each = var.services
 230:
 231:   listener_arn = local.service_alb[each.key].listener_arn
```

Linhas 243–249:

```hcl
 243:   }
 244: }
 245:
 246: resource "aws_route53_record" "svc" {
 247:   for_each = var.services
 248:
 249:   zone_id = var.route53_zone_id
```

Linhas 258–264:

```hcl
 258: }
 259:
 260: # ----------------------------- Service ---------------------------------------
 261: resource "aws_ecs_service" "svc" {
 262:   for_each = var.services
 263:
 264:   name                               = "${var.name}-${each.key}"
```

Linhas 302–308:

```hcl
 302: }
 303:
 304: # ----------------------------- Autoscaling (Reliability) ---------------------
 305: resource "aws_appautoscaling_target" "svc" {
 306:   for_each = local.autoscaled
 307:
 308:   service_namespace  = "ecs"
```

Linhas 312–318:

```hcl
 312:   max_capacity       = each.value.desired_count * var.autoscaling_max_multiplier
 313: }
 314:
 315: resource "aws_appautoscaling_policy" "cpu" {
 316:   for_each = local.autoscaled
 317:
 318:   name               = "${var.name}-${each.key}-cpu"
```

## Item 06

**Requisito:** 2.2.7

**Tema:** Acesso administrativo não-console cifrado

### `modules/edge/alb.tf`

Linhas 6–12:

```hcl
   6: ###############################################################################
   7:
   8: # ----------------------------- Security groups -------------------------------
   9: resource "aws_security_group" "public_alb" {
  10:   name        = "${var.name}-alb-public-sg"
  11:   description = "ALB publico: somente HTTPS 443 da internet"
  12:   vpc_id      = var.vpc_id
```

Linhas 18–24:

```hcl
  18:   }
  19: }
  20:
  21: resource "aws_vpc_security_group_ingress_rule" "public_alb_https_v4" {
  22:   security_group_id = aws_security_group.public_alb.id
  23:   description       = "HTTPS da internet (IPv4)"
  24:   ip_protocol       = "tcp"
```

Linhas 27–33:

```hcl
  27:   cidr_ipv4         = "0.0.0.0/0"
  28: }
  29:
  30: resource "aws_vpc_security_group_ingress_rule" "public_alb_https_v6" {
  31:   security_group_id = aws_security_group.public_alb.id
  32:   description       = "HTTPS da internet (IPv6)"
  33:   ip_protocol       = "tcp"
```

Linhas 36–42:

```hcl
  36:   cidr_ipv6         = "::/0"
  37: }
  38:
  39: resource "aws_security_group" "internal_alb" {
  40:   name        = "${var.name}-alb-internal-sg"
  41:   description = "ALB interno: HTTPS somente dos CIDRs administrativos"
  42:   vpc_id      = var.vpc_id
```

Linhas 48–54:

```hcl
  48:   }
  49: }
  50:
  51: resource "aws_vpc_security_group_ingress_rule" "internal_alb_https" {
  52:   for_each = toset(var.admin_cidrs)
  53:
  54:   security_group_id = aws_security_group.internal_alb.id
```

Linhas 63–73:

```hcl
  63: # referenciando o SG de cada serviço (menor privilégio, sem 0.0.0.0/0).
  64:
  65: # ----------------------------- Bucket de access logs -------------------------
  66: data "aws_elb_service_account" "this" {}
  67:
  68: resource "aws_s3_bucket" "alb_logs" {
  69:   #checkov:skip=CKV_AWS_145:Access logs de ALB so suportam SSE-S3 (AES256); SSE-KMS nao e aceito pelo servico (ver docs/LIMITATIONS.md).
  70:   #checkov:skip=CKV_AWS_18:Bucket de logs; logging de acesso recursivo nao se aplica.
  71:   #checkov:skip=CKV_AWS_144:Replicacao cross-region fora do escopo do laboratorio.
  72:   #checkov:skip=CKV2_AWS_62:Notificacoes de evento nao necessarias.
  73:   count = var.enable_access_logs ? 1 : 0
```

Linhas 77–83:

```hcl
  77:   tags = merge(var.tags, { Name = "${var.name}-alb-logs", Purpose = "alb-access-logs" })
  78: }
  79:
  80: resource "aws_s3_bucket_ownership_controls" "alb_logs" {
  81:   count = var.enable_access_logs ? 1 : 0
  82:
  83:   bucket = aws_s3_bucket.alb_logs[0].id
```

Linhas 87–93:

```hcl
  87:   }
  88: }
  89:
  90: resource "aws_s3_bucket_public_access_block" "alb_logs" {
  91:   count = var.enable_access_logs ? 1 : 0
  92:
  93:   bucket                  = aws_s3_bucket.alb_logs[0].id
```

Linhas 97–103:

```hcl
  97:   restrict_public_buckets = true
  98: }
  99:
 100: resource "aws_s3_bucket_versioning" "alb_logs" {
 101:   count = var.enable_access_logs ? 1 : 0
 102:
 103:   bucket = aws_s3_bucket.alb_logs[0].id
```

Linhas 107–113:

```hcl
 107:   }
 108: }
 109:
 110: resource "aws_s3_bucket_server_side_encryption_configuration" "alb_logs" {
 111:   count = var.enable_access_logs ? 1 : 0
 112:
 113:   bucket = aws_s3_bucket.alb_logs[0].id
```

Linhas 119–125:

```hcl
 119:   }
 120: }
 121:
 122: resource "aws_s3_bucket_lifecycle_configuration" "alb_logs" {
 123:   count = var.enable_access_logs ? 1 : 0
 124:
 125:   bucket = aws_s3_bucket.alb_logs[0].id
```

Linhas 151–157:

```hcl
 151:   depends_on = [aws_s3_bucket_versioning.alb_logs]
 152: }
 153:
 154: data "aws_iam_policy_document" "alb_logs" {
 155:   count = var.enable_access_logs ? 1 : 0
 156:
 157:   statement {
```

Linhas 197–203:

```hcl
 197:   }
 198: }
 199:
 200: resource "aws_s3_bucket_policy" "alb_logs" {
 201:   count = var.enable_access_logs ? 1 : 0
 202:
 203:   bucket = aws_s3_bucket.alb_logs[0].id
```

Linhas 207–213:

```hcl
 207: }
 208:
 209: # ----------------------------- Load balancers --------------------------------
 210: resource "aws_lb" "public" {
 211:   name               = "${var.name}-public"
 212:   load_balancer_type = "application"
 213:   internal           = false
```

Linhas 233–239:

```hcl
 233:   depends_on = [aws_s3_bucket_policy.alb_logs]
 234: }
 235:
 236: resource "aws_lb" "internal" {
 237:   name               = "${var.name}-internal"
 238:   load_balancer_type = "application"
 239:   internal           = true
```

Linhas 260–266:

```hcl
 260: }
 261:
 262: # Somente HTTPS. Nao ha listener 80: reduz superficie e evita regra 0.0.0.0/0 na porta 80.
 263: resource "aws_lb_listener" "public_https" {
 264:   load_balancer_arn = aws_lb.public.arn
 265:   port              = 443
 266:   protocol          = "HTTPS"
```

Linhas 278–284:

```hcl
 278:   }
 279: }
 280:
 281: resource "aws_lb_listener" "internal_https" {
 282:   load_balancer_arn = aws_lb.internal.arn
 283:   port              = 443
 284:   protocol          = "HTTPS"
```

### `modules/workload/services.tf`

Linhas 2–19:

```hcl
   2: # Serviços ECS Fargate (um conjunto de recursos por item de var.services)
   3: ###############################################################################
   4:
   5: resource "aws_cloudwatch_log_group" "svc" {
   6:   for_each = var.services
   7:
   8:   name              = "/ecs/${var.name}/${each.key}"
   9:   retention_in_days = var.log_retention_days
  10:   kms_key_id        = var.kms_logs_key_arn
  11:
  12:   tags = var.tags
  13: }
  14:
  15: # ----------------------------- Security groups -------------------------------
  16: resource "aws_security_group" "svc" {
  17:   for_each = var.services
  18:
  19:   name        = "${var.name}-${each.key}-sg"
```

Linhas 27–33:

```hcl
  27:   }
  28: }
  29:
  30: resource "aws_vpc_security_group_ingress_rule" "svc_from_alb" {
  31:   for_each = var.services
  32:
  33:   security_group_id            = aws_security_group.svc[each.key].id
```

Linhas 39–45:

```hcl
  39: }
  40:
  41: # ALB -> tarefa (egress do SG do ALB restrito ao SG do serviço)
  42: resource "aws_vpc_security_group_egress_rule" "alb_to_svc" {
  43:   for_each = var.services
  44:
  45:   security_group_id            = local.service_alb[each.key].sg_id
```

Linhas 51–57:

```hcl
  51: }
  52:
  53: # Tarefa -> RDS / Redis (e as regras de entrada correspondentes nos SGs de dados)
  54: resource "aws_vpc_security_group_egress_rule" "svc_to_rds" {
  55:   for_each = local.services_with_db
  56:
  57:   security_group_id            = aws_security_group.svc[each.key].id
```

Linhas 62–68:

```hcl
  62:   referenced_security_group_id = var.rds_security_group_id
  63: }
  64:
  65: resource "aws_vpc_security_group_ingress_rule" "rds_from_svc" {
  66:   for_each = local.services_with_db
  67:
  68:   security_group_id            = var.rds_security_group_id
```

Linhas 73–79:

```hcl
  73:   referenced_security_group_id = aws_security_group.svc[each.key].id
  74: }
  75:
  76: resource "aws_vpc_security_group_egress_rule" "svc_to_redis" {
  77:   for_each = local.services_with_redis
  78:
  79:   security_group_id            = aws_security_group.svc[each.key].id
```

Linhas 84–90:

```hcl
  84:   referenced_security_group_id = var.redis_security_group_id
  85: }
  86:
  87: resource "aws_vpc_security_group_ingress_rule" "redis_from_svc" {
  88:   for_each = local.services_with_redis
  89:
  90:   security_group_id            = var.redis_security_group_id
```

Linhas 97–103:

```hcl
  97:
  98: # HTTPS de saída: VPC (endpoints) + destinos permitidos (NAT). Em CDE real, restrinja
  99: # egress_allowed_cidrs aos adquirentes/APIs necessários (PCI DSS 1.3.2).
 100: resource "aws_vpc_security_group_egress_rule" "svc_https_vpc" {
 101:   for_each = var.services
 102:
 103:   security_group_id = aws_security_group.svc[each.key].id
```

Linhas 109–115:

```hcl
 109: }
 110:
 111: # HTTPS para S3 usando prefix list gerenciada pela AWS
 112: resource "aws_vpc_security_group_egress_rule" "svc_https_s3" {
 113:   for_each = var.enable_s3_endpoint_egress ? var.services : {}
 114:
 115:   security_group_id = aws_security_group.svc[each.key].id
```

Linhas 120–126:

```hcl
 120:   prefix_list_id    = var.s3_prefix_list_id
 121: }
 122:
 123: resource "aws_vpc_security_group_egress_rule" "svc_https_allowed" {
 124:   for_each = {
 125:     for pair in setproduct(keys(var.services), var.egress_allowed_cidrs) :
 126:     "${pair[0]}|${pair[1]}" => { svc = pair[0], cidr = pair[1] }
```

Linhas 135–141:

```hcl
 135: }
 136:
 137: # ----------------------------- Task definition -------------------------------
 138: resource "aws_ecs_task_definition" "svc" {
 139:   for_each = var.services
 140:
 141:   family                   = "${var.name}-${each.key}"
```

Linhas 198–205:

```hcl
 198: }
 199:
 200: # ----------------------------- Target group + roteamento ---------------------
 201: resource "aws_lb_target_group" "svc" {
 202:   #checkov:skip=CKV_AWS_378:ALB->tarefa em HTTP dentro da VPC (subnets privadas). TLS fim-a-fim exige certificado na aplicacao; residual documentado em docs/LIMITATIONS.md.
 203:   for_each = var.services
 204:
 205:   name                 = substr("${var.name}-${each.key}", 0, 32)
```

Linhas 225–231:

```hcl
 225:   }
 226: }
 227:
 228: resource "aws_lb_listener_rule" "svc" {
 229:   for_each = var.services
 230:
 231:   listener_arn = local.service_alb[each.key].listener_arn
```

Linhas 243–249:

```hcl
 243:   }
 244: }
 245:
 246: resource "aws_route53_record" "svc" {
 247:   for_each = var.services
 248:
 249:   zone_id = var.route53_zone_id
```

Linhas 258–264:

```hcl
 258: }
 259:
 260: # ----------------------------- Service ---------------------------------------
 261: resource "aws_ecs_service" "svc" {
 262:   for_each = var.services
 263:
 264:   name                               = "${var.name}-${each.key}"
```

Linhas 302–308:

```hcl
 302: }
 303:
 304: # ----------------------------- Autoscaling (Reliability) ---------------------
 305: resource "aws_appautoscaling_target" "svc" {
 306:   for_each = local.autoscaled
 307:
 308:   service_namespace  = "ecs"
```

Linhas 312–318:

```hcl
 312:   max_capacity       = each.value.desired_count * var.autoscaling_max_multiplier
 313: }
 314:
 315: resource "aws_appautoscaling_policy" "cpu" {
 316:   for_each = local.autoscaled
 317:
 318:   name               = "${var.name}-${each.key}-cpu"
```

## Item 07

**Requisito:** 3.3

**Tema:** SAD/dados sensíveis não armazenados

### `modules/data/rds.tf`

Linhas 14–20:

```hcl
  14:   ]
  15: }
  16:
  17: resource "aws_security_group" "rds" {
  18:   name        = "${var.name}-rds-sg"
  19:   description = "RDS PostgreSQL: acesso somente a partir dos SGs das aplicacoes (regras em workload)"
  20:   vpc_id      = var.vpc_id
```

Linhas 26–39:

```hcl
  26:   }
  27: }
  28:
  29: resource "aws_db_subnet_group" "this" {
  30:   name       = "${var.name}-db"
  31:   subnet_ids = var.data_subnet_ids
  32:
  33:   tags = merge(var.tags, { Name = "${var.name}-db-subnet-group" })
  34: }
  35:
  36: resource "aws_db_parameter_group" "this" {
  37:   name_prefix = "${var.name}-pg16-"
  38:   family      = "postgres16"
  39:   description = "Parametros de seguranca ${var.name}"
```

Linhas 42–48:

```hcl
  42:     for_each = var.rds_enforce_tls ? [1] : []
  43:
  44:     content {
  45:       name         = "rds.force_ssl"
  46:       value        = "1"
  47:       apply_method = "immediate"
  48:     }
```

Linhas 75–81:

```hcl
  75:   }
  76: }
  77:
  78: data "aws_iam_policy_document" "rds_monitoring_assume" {
  79:   statement {
  80:     effect  = "Allow"
  81:     actions = ["sts:AssumeRole"]
```

Linhas 87–93:

```hcl
  87:   }
  88: }
  89:
  90: resource "aws_iam_role" "rds_monitoring" {
  91:   count = var.rds_audit_logging ? 1 : 0
  92:
  93:   name               = "${var.name}-rds-enhanced-monitoring"
```

Linhas 96–109:

```hcl
  96:   tags = var.tags
  97: }
  98:
  99: resource "aws_iam_role_policy_attachment" "rds_monitoring" {
 100:   count = var.rds_audit_logging ? 1 : 0
 101:
 102:   role       = aws_iam_role.rds_monitoring[0].name
 103:   policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonRDSEnhancedMonitoringRole"
 104: }
 105:
 106: resource "aws_db_instance" "primary" {
 107:   identifier     = "${var.name}-pg"
 108:   engine         = "postgres"
 109:   engine_version = var.rds_engine_version
```

Linhas 120–130:

```hcl
 120:   max_allocated_storage = var.rds_max_allocated_storage > 0 ? var.rds_max_allocated_storage : null
 121:   storage_type          = "gp3"
 122:   storage_encrypted     = true
 123:   kms_key_id            = var.kms_data_key_arn
 124:
 125:   db_subnet_group_name   = aws_db_subnet_group.this.name
 126:   vpc_security_group_ids = [aws_security_group.rds.id]
 127:   publicly_accessible    = false
 128:   parameter_group_name   = aws_db_parameter_group.this.name
 129:
 130:   multi_az                            = var.rds_multi_az
```

Linhas 135–141:

```hcl
 135:   backup_retention_period   = var.rds_backup_retention_days
 136:   backup_window             = "05:00-06:00"
 137:   maintenance_window        = "sun:06:30-sun:07:30"
 138:   deletion_protection       = var.rds_deletion_protection
 139:   skip_final_snapshot       = var.rds_skip_final_snapshot
 140:   final_snapshot_identifier = var.rds_skip_final_snapshot ? null : "${var.name}-pg-final"
 141:
```

Linhas 151–157:

```hcl
 151:   depends_on = [aws_iam_role_policy_attachment.rds_monitoring]
 152: }
 153:
 154: resource "aws_db_instance" "replica" {
 155:   #checkov:skip=CKV_AWS_133:Backups sao realizados a partir da instancia primaria; replica serve apenas leitura (query-api).
 156:   count = var.rds_create_replica ? 1 : 0
 157:
```

Linhas 161–175:

```hcl
 161:   multi_az            = var.rds_multi_az
 162:
 163:   storage_encrypted      = true
 164:   kms_key_id             = var.kms_data_key_arn
 165:   vpc_security_group_ids = [aws_security_group.rds.id]
 166:   parameter_group_name   = aws_db_parameter_group.this.name
 167:   publicly_accessible    = false
 168:
 169:   iam_database_authentication_enabled = var.rds_iam_auth
 170:   auto_minor_version_upgrade          = true
 171:   copy_tags_to_snapshot               = true
 172:   deletion_protection                 = var.rds_deletion_protection
 173:   skip_final_snapshot                 = true
 174:
 175:   enabled_cloudwatch_logs_exports = var.rds_audit_logging ? ["postgresql", "upgrade"] : []
```

### `modules/edge/waf.tf`

Linhas 2–12:

```hcl
   2: # WAFv2 no ALB público (PCI DSS 6.4.2 - solução técnica automatizada para apps web públicas)
   3: ###############################################################################
   4:
   5: resource "aws_wafv2_web_acl" "public" {
   6:   count = var.enable_waf ? 1 : 0
   7:
   8:   name        = "${var.name}-public-acl"
   9:   description = "WAF do ALB publico (${var.name})"
  10:   scope       = "REGIONAL"
  11:
  12:   default_action {
```

Linhas 158–188:

```hcl
 158:   tags = var.tags
 159: }
 160:
 161: resource "aws_wafv2_web_acl_association" "public" {
 162:   count = var.enable_waf ? 1 : 0
 163:
 164:   resource_arn = aws_lb.public.arn
 165:   web_acl_arn  = aws_wafv2_web_acl.public[0].arn
 166: }
 167:
 168: # O nome do log group PRECISA começar com "aws-waf-logs-"
 169: resource "aws_cloudwatch_log_group" "waf" {
 170:   count = var.enable_waf ? 1 : 0
 171:
 172:   name              = "aws-waf-logs-${var.name}"
 173:   retention_in_days = var.log_retention_days
 174:   kms_key_id        = var.kms_logs_key_arn
 175:
 176:   tags = var.tags
 177: }
 178:
 179: data "aws_iam_policy_document" "waf_logs" {
 180:   count = var.enable_waf ? 1 : 0
 181:
 182:   statement {
 183:     effect    = "Allow"
 184:     actions   = ["logs:CreateLogStream", "logs:PutLogEvents"]
 185:     resources = ["${aws_cloudwatch_log_group.waf[0].arn}:*"]
 186:
 187:     principals {
 188:       type        = "Service"
```

Linhas 203–220:

```hcl
 203:   }
 204: }
 205:
 206: resource "aws_cloudwatch_log_resource_policy" "waf" {
 207:   count = var.enable_waf ? 1 : 0
 208:
 209:   policy_name     = "${var.name}-waf-log-delivery"
 210:   policy_document = data.aws_iam_policy_document.waf_logs[0].json
 211: }
 212:
 213: resource "aws_wafv2_web_acl_logging_configuration" "public" {
 214:   count = var.enable_waf ? 1 : 0
 215:
 216:   resource_arn            = aws_wafv2_web_acl.public[0].arn
 217:   log_destination_configs = [aws_cloudwatch_log_group.waf[0].arn]
 218:
 219:   # Nunca registrar credenciais/cookies de sessão (PCI DSS 3.3.1 / 8.3.1)
 220:   redacted_fields {
```

Linhas 229–233:

```hcl
 229:     }
 230:   }
 231:
 232:   depends_on = [aws_cloudwatch_log_resource_policy.waf]
 233: }
```

## Item 09

**Requisito:** 3.6 / 3.7

**Tema:** Gestão de chaves

### `modules/data/secrets.tf`

Linhas 5–32:

```hcl
   5: #  - segredos de aplicacao: somente o "container"; valores via CLI/CI, fora do state
   6: ###############################################################################
   7:
   8: resource "aws_secretsmanager_secret" "redis_auth" {
   9:   #checkov:skip=CKV2_AWS_57:Rotacao do token Redis e manual (ElastiCache nao suporta rotacao nativa via Secrets Manager). Ver docs/LIMITATIONS.md.
  10:   name                    = "${var.name}/redis/auth-token"
  11:   description             = "Token AUTH do ElastiCache Redis"
  12:   kms_key_id              = var.kms_secrets_key_arn
  13:   recovery_window_in_days = var.secret_recovery_days
  14:
  15:   tags = var.tags
  16: }
  17:
  18: resource "aws_secretsmanager_secret_version" "redis_auth" {
  19:   secret_id     = aws_secretsmanager_secret.redis_auth.id
  20:   secret_string = random_password.redis.result
  21: }
  22:
  23: resource "aws_secretsmanager_secret" "app" {
  24:   #checkov:skip=CKV2_AWS_57:Chaves criptograficas de aplicacao (JWT/AES) seguem ciclo de rotacao proprio da aplicacao (PCI DSS 3.7.4).
  25:   for_each = toset(var.app_secret_names)
  26:
  27:   name                    = "${var.name}/app/${each.key}"
  28:   description             = "Segredo de aplicacao ${each.key} (valor definido fora do Terraform)"
  29:   kms_key_id              = var.kms_secrets_key_arn
  30:   recovery_window_in_days = var.secret_recovery_days
  31:
  32:   tags = var.tags
```

### `modules/security-baseline/kms.tf`

Linhas 3–9:

```hcl
   3: #   data    -> RDS, ElastiCache, ECR, EBS
   4: #   secrets -> Secrets Manager
   5: #   logs    -> CloudWatch Logs
   6: #   audit   -> S3 de auditoria (CloudTrail/Config)
   7: #   alerts  -> SNS de alertas de segurança
   8: ###############################################################################
   9:
```

Linhas 12–23:

```hcl
  12:     data    = { description = "Dados em repouso (RDS, ElastiCache, ECR, EBS)", services = [], mode = "none" }
  13:     secrets = { description = "AWS Secrets Manager", services = [], mode = "none" }
  14:     logs    = { description = "CloudWatch Logs", services = ["logs.${var.region}.amazonaws.com"], mode = "enc_context" }
  15:     audit   = { description = "Bucket de auditoria (CloudTrail/Config)", services = ["cloudtrail.amazonaws.com", "config.amazonaws.com"], mode = "source_account" }
  16:     alerts  = { description = "SNS de alertas de seguranca", services = ["events.amazonaws.com", "cloudwatch.amazonaws.com"], mode = "service_only" }
  17:   }
  18: }
  19:
  20: data "aws_iam_policy_document" "key" {
  21:   for_each = var.create_cmk ? local.keys : {}
  22:
  23:   # Delega a administração às políticas IAM da conta (padrão AWS). O controle fino
```

Linhas 108–114:

```hcl
 108:   }
 109: }
 110:
 111: resource "aws_kms_key" "this" {
 112:   for_each = var.create_cmk ? local.keys : {}
 113:
 114:   description             = "${var.name} - ${each.value.description}"
```

Linhas 119–125:

```hcl
 119:   tags = merge(var.tags, { Name = "${var.name}-${each.key}", Purpose = each.key })
 120: }
 121:
 122: resource "aws_kms_alias" "this" {
 123:   for_each = var.create_cmk ? local.keys : {}
 124:
 125:   name          = "alias/${var.name}-${each.key}"
```

## Item 12

**Requisito:** 6.3.1 / 6.3.2

**Tema:** Identificar vulnerabilidades / inventário

### `modules/security-baseline/detection.tf`

Linhas 1–8:

```hcl
   1: ###############################################################################
   2: # Detecção: GuardDuty, Security Hub, Inspector (PCI DSS 5.x, 6.3.1, 11.3, 11.5)
   3: ###############################################################################
   4:
   5: resource "aws_guardduty_detector" "this" {
   6:   count = var.enable_guardduty ? 1 : 0
   7:
   8:   enable                       = true
```

Linhas 11–17:

```hcl
  11:   tags = var.tags
  12: }
  13:
  14: resource "aws_guardduty_detector_feature" "this" {
  15:   for_each = var.enable_guardduty ? toset(["S3_DATA_EVENTS", "EBS_MALWARE_PROTECTION", "RDS_LOGIN_EVENTS"]) : toset([])
  16:
  17:   detector_id = aws_guardduty_detector.this[0].id
```

Linhas 19–25:

```hcl
  19:   status      = "ENABLED"
  20: }
  21:
  22: resource "aws_guardduty_detector_feature" "runtime" {
  23:   count = var.enable_guardduty ? 1 : 0
  24:
  25:   detector_id = aws_guardduty_detector.this[0].id
```

Linhas 32–38:

```hcl
  32:   }
  33: }
  34:
  35: resource "aws_securityhub_account" "this" {
  36:   count = var.enable_securityhub ? 1 : 0
  37:
  38:   enable_default_standards = false
```

Linhas 41–61:

```hcl
  41:   depends_on = [aws_config_configuration_recorder_status.this]
  42: }
  43:
  44: resource "aws_securityhub_standards_subscription" "pci" {
  45:   count = var.enable_securityhub ? 1 : 0
  46:
  47:   standards_arn = "arn:aws:securityhub:${var.region}::standards/pci-dss/v/4.0.1"
  48:   depends_on    = [aws_securityhub_account.this]
  49: }
  50:
  51: resource "aws_securityhub_standards_subscription" "fsbp" {
  52:   count = var.enable_securityhub ? 1 : 0
  53:
  54:   standards_arn = "arn:aws:securityhub:${var.region}::standards/aws-foundational-security-best-practices/v/1.0.0"
  55:   depends_on    = [aws_securityhub_account.this]
  56: }
  57:
  58: resource "aws_inspector2_enabler" "this" {
  59:   count = var.enable_inspector ? 1 : 0
  60:
  61:   account_ids    = [var.account_id]
```

Linhas 63–69:

```hcl
  63: }
  64:
  65: # Scan avançado contínuo (Inspector) em todos os repositórios ECR da conta/região
  66: resource "aws_ecr_registry_scanning_configuration" "this" {
  67:   count = var.enable_inspector ? 1 : 0
  68:
  69:   scan_type = "ENHANCED"
```

### `modules/workload/ecr.tf`

Linhas 2–8:

```hcl
   2: # ECR: imagens imutáveis, criptografadas e com scan (PCI DSS 6.3.1 / 6.3.2)
   3: ###############################################################################
   4:
   5: resource "aws_ecr_repository" "svc" {
   6:   for_each = var.services
   7:
   8:   name                 = "${var.name}/${each.key}"
```

Linhas 20–26:

```hcl
  20:   tags = merge(var.tags, { Name = "${var.name}-${each.key}" })
  21: }
  22:
  23: resource "aws_ecr_lifecycle_policy" "svc" {
  24:   for_each = var.services
  25:
  26:   repository = aws_ecr_repository.svc[each.key].name
```

## Item 13

**Requisito:** 6.4.2

**Tema:** Proteção automatizada de aplicações web públicas

### `modules/edge/waf.tf`

Linhas 2–12:

```hcl
   2: # WAFv2 no ALB público (PCI DSS 6.4.2 - solução técnica automatizada para apps web públicas)
   3: ###############################################################################
   4:
   5: resource "aws_wafv2_web_acl" "public" {
   6:   count = var.enable_waf ? 1 : 0
   7:
   8:   name        = "${var.name}-public-acl"
   9:   description = "WAF do ALB publico (${var.name})"
  10:   scope       = "REGIONAL"
  11:
  12:   default_action {
```

Linhas 158–188:

```hcl
 158:   tags = var.tags
 159: }
 160:
 161: resource "aws_wafv2_web_acl_association" "public" {
 162:   count = var.enable_waf ? 1 : 0
 163:
 164:   resource_arn = aws_lb.public.arn
 165:   web_acl_arn  = aws_wafv2_web_acl.public[0].arn
 166: }
 167:
 168: # O nome do log group PRECISA começar com "aws-waf-logs-"
 169: resource "aws_cloudwatch_log_group" "waf" {
 170:   count = var.enable_waf ? 1 : 0
 171:
 172:   name              = "aws-waf-logs-${var.name}"
 173:   retention_in_days = var.log_retention_days
 174:   kms_key_id        = var.kms_logs_key_arn
 175:
 176:   tags = var.tags
 177: }
 178:
 179: data "aws_iam_policy_document" "waf_logs" {
 180:   count = var.enable_waf ? 1 : 0
 181:
 182:   statement {
 183:     effect    = "Allow"
 184:     actions   = ["logs:CreateLogStream", "logs:PutLogEvents"]
 185:     resources = ["${aws_cloudwatch_log_group.waf[0].arn}:*"]
 186:
 187:     principals {
 188:       type        = "Service"
```

Linhas 203–220:

```hcl
 203:   }
 204: }
 205:
 206: resource "aws_cloudwatch_log_resource_policy" "waf" {
 207:   count = var.enable_waf ? 1 : 0
 208:
 209:   policy_name     = "${var.name}-waf-log-delivery"
 210:   policy_document = data.aws_iam_policy_document.waf_logs[0].json
 211: }
 212:
 213: resource "aws_wafv2_web_acl_logging_configuration" "public" {
 214:   count = var.enable_waf ? 1 : 0
 215:
 216:   resource_arn            = aws_wafv2_web_acl.public[0].arn
 217:   log_destination_configs = [aws_cloudwatch_log_group.waf[0].arn]
 218:
 219:   # Nunca registrar credenciais/cookies de sessão (PCI DSS 3.3.1 / 8.3.1)
 220:   redacted_fields {
```

Linhas 229–233:

```hcl
 229:     }
 230:   }
 231:
 232:   depends_on = [aws_cloudwatch_log_resource_policy.waf]
 233: }
```

## Item 14

**Requisito:** 6.5.1

**Tema:** Controle de mudanças

### `docs/EXPERIMENT-PROTOCOL.md`

Linhas 14–20:

```hcl
  14: | Padronização | Nº de arquivos/recursos duplicados vs. legado; mesmo módulo reutilizado nos 3 cenários | `docs/LEGACY-ANALYSIS.md`, diff dos perfis |
  15: | Rastreabilidade | Commit, hash do perfil, versões das ferramentas, SHA-256 das saídas | `evidence/*/*/metadata.env`, `SHA256SUMS.txt` |
  16: | Redução de falhas | Nº de checks reprovados (Checkov/Trivy) por cenário; severidades Trivy | `evidence/comparison.csv`, `failed_checks_diff.csv` |
  17: | Evidências técnicas | Config rules, achados Security Hub PCI v4.0.1, GuardDuty, saídas `terraform test`/Conftest | `evidence/*/aws-*/`, `test.txt`, `conftest.json` |
  18: | Cobertura PCI | Requisitos com cobertura Total/Parcial/Nenhuma | `docs/PCI-DSS-MAPPING.md` |
  19:
  20: ## Procedimento (por cenário)
```

## Item 15

**Requisito:** 7.2.x

**Tema:** Menor privilégio

### `modules/workload/iam.tf`

Linhas 5–11:

```hcl
   5: #   task role     : identidade da aplicação; sem permissões por padrão
   6: ###############################################################################
   7:
   8: data "aws_iam_policy_document" "ecs_assume" {
   9:   statement {
  10:     effect  = "Allow"
  11:     actions = ["sts:AssumeRole"]
```

Linhas 23–29:

```hcl
  23:   }
  24: }
  25:
  26: data "aws_iam_policy_document" "execution" {
  27:   #checkov:skip=CKV_AWS_356:ecr:GetAuthorizationToken nao suporta restricao de recurso (exige "*"), conforme documentacao AWS.
  28:   #checkov:skip=CKV_AWS_111:Acoes de escrita limitadas a recursos especificos; GetAuthorizationToken exige "*".
  29:   for_each = var.services
```

Linhas 76–82:

```hcl
  76:   }
  77: }
  78:
  79: resource "aws_iam_role" "execution" {
  80:   for_each = var.services
  81:
  82:   name               = "${var.name}-${each.key}-exec"
```

Linhas 85–91:

```hcl
  85:   tags = var.tags
  86: }
  87:
  88: resource "aws_iam_role_policy" "execution" {
  89:   for_each = var.services
  90:
  91:   name   = "task-execution"
```

Linhas 93–99:

```hcl
  93:   policy = data.aws_iam_policy_document.execution[each.key].json
  94: }
  95:
  96: resource "aws_iam_role" "task" {
  97:   for_each = var.services
  98:
  99:   name               = "${var.name}-${each.key}-task"
```

## Item 16

**Requisito:** 8.3.6 / 8.3.9

**Tema:** Política de senhas e autenticação

### `modules/security-baseline/account.tf`

Linhas 3–9:

```hcl
   3: ###############################################################################
   4:
   5: # PCI DSS 8.3.6 (12+ caracteres) e 8.3.9 (troca a cada 90 dias se só senha)
   6: resource "aws_iam_account_password_policy" "this" {
   7:   count = var.enable_account_hardening ? 1 : 0
   8:
   9:   minimum_password_length        = 14
```

Linhas 16–22:

```hcl
  16:   password_reuse_prevention      = 24
  17: }
  18:
  19: resource "aws_s3_account_public_access_block" "this" {
  20:   count = var.enable_account_hardening ? 1 : 0
  21:
  22:   block_public_acls       = true
```

Linhas 25–44:

```hcl
  25:   restrict_public_buckets = true
  26: }
  27:
  28: resource "aws_ebs_encryption_by_default" "this" {
  29:   count = var.enable_account_hardening ? 1 : 0
  30:
  31:   enabled = true
  32: }
  33:
  34: resource "aws_ebs_default_kms_key" "this" {
  35:   count = var.enable_account_hardening && var.create_cmk ? 1 : 0
  36:
  37:   key_arn    = aws_kms_key.this["data"].arn
  38:   depends_on = [aws_ebs_encryption_by_default.this]
  39: }
  40:
  41: resource "aws_accessanalyzer_analyzer" "this" {
  42:   count = var.enable_access_analyzer ? 1 : 0
  43:
  44:   analyzer_name = "${var.name}-account-analyzer"
```

## Item 18

**Requisito:** 8.6.2

**Tema:** Credenciais de contas de aplicação e sistema com login interativo

### `modules/data/rds.tf`

Linhas 14–20:

```hcl
  14:   ]
  15: }
  16:
  17: resource "aws_security_group" "rds" {
  18:   name        = "${var.name}-rds-sg"
  19:   description = "RDS PostgreSQL: acesso somente a partir dos SGs das aplicacoes (regras em workload)"
  20:   vpc_id      = var.vpc_id
```

Linhas 26–39:

```hcl
  26:   }
  27: }
  28:
  29: resource "aws_db_subnet_group" "this" {
  30:   name       = "${var.name}-db"
  31:   subnet_ids = var.data_subnet_ids
  32:
  33:   tags = merge(var.tags, { Name = "${var.name}-db-subnet-group" })
  34: }
  35:
  36: resource "aws_db_parameter_group" "this" {
  37:   name_prefix = "${var.name}-pg16-"
  38:   family      = "postgres16"
  39:   description = "Parametros de seguranca ${var.name}"
```

Linhas 42–48:

```hcl
  42:     for_each = var.rds_enforce_tls ? [1] : []
  43:
  44:     content {
  45:       name         = "rds.force_ssl"
  46:       value        = "1"
  47:       apply_method = "immediate"
  48:     }
```

Linhas 75–81:

```hcl
  75:   }
  76: }
  77:
  78: data "aws_iam_policy_document" "rds_monitoring_assume" {
  79:   statement {
  80:     effect  = "Allow"
  81:     actions = ["sts:AssumeRole"]
```

Linhas 87–93:

```hcl
  87:   }
  88: }
  89:
  90: resource "aws_iam_role" "rds_monitoring" {
  91:   count = var.rds_audit_logging ? 1 : 0
  92:
  93:   name               = "${var.name}-rds-enhanced-monitoring"
```

Linhas 96–109:

```hcl
  96:   tags = var.tags
  97: }
  98:
  99: resource "aws_iam_role_policy_attachment" "rds_monitoring" {
 100:   count = var.rds_audit_logging ? 1 : 0
 101:
 102:   role       = aws_iam_role.rds_monitoring[0].name
 103:   policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonRDSEnhancedMonitoringRole"
 104: }
 105:
 106: resource "aws_db_instance" "primary" {
 107:   identifier     = "${var.name}-pg"
 108:   engine         = "postgres"
 109:   engine_version = var.rds_engine_version
```

Linhas 120–130:

```hcl
 120:   max_allocated_storage = var.rds_max_allocated_storage > 0 ? var.rds_max_allocated_storage : null
 121:   storage_type          = "gp3"
 122:   storage_encrypted     = true
 123:   kms_key_id            = var.kms_data_key_arn
 124:
 125:   db_subnet_group_name   = aws_db_subnet_group.this.name
 126:   vpc_security_group_ids = [aws_security_group.rds.id]
 127:   publicly_accessible    = false
 128:   parameter_group_name   = aws_db_parameter_group.this.name
 129:
 130:   multi_az                            = var.rds_multi_az
```

Linhas 135–141:

```hcl
 135:   backup_retention_period   = var.rds_backup_retention_days
 136:   backup_window             = "05:00-06:00"
 137:   maintenance_window        = "sun:06:30-sun:07:30"
 138:   deletion_protection       = var.rds_deletion_protection
 139:   skip_final_snapshot       = var.rds_skip_final_snapshot
 140:   final_snapshot_identifier = var.rds_skip_final_snapshot ? null : "${var.name}-pg-final"
 141:
```

Linhas 151–157:

```hcl
 151:   depends_on = [aws_iam_role_policy_attachment.rds_monitoring]
 152: }
 153:
 154: resource "aws_db_instance" "replica" {
 155:   #checkov:skip=CKV_AWS_133:Backups sao realizados a partir da instancia primaria; replica serve apenas leitura (query-api).
 156:   count = var.rds_create_replica ? 1 : 0
 157:
```

Linhas 161–175:

```hcl
 161:   multi_az            = var.rds_multi_az
 162:
 163:   storage_encrypted      = true
 164:   kms_key_id             = var.kms_data_key_arn
 165:   vpc_security_group_ids = [aws_security_group.rds.id]
 166:   parameter_group_name   = aws_db_parameter_group.this.name
 167:   publicly_accessible    = false
 168:
 169:   iam_database_authentication_enabled = var.rds_iam_auth
 170:   auto_minor_version_upgrade          = true
 171:   copy_tags_to_snapshot               = true
 172:   deletion_protection                 = var.rds_deletion_protection
 173:   skip_final_snapshot                 = true
 174:
 175:   enabled_cloudwatch_logs_exports = var.rds_audit_logging ? ["postgresql", "upgrade"] : []
```

### `modules/data/secrets.tf`

Linhas 5–32:

```hcl
   5: #  - segredos de aplicacao: somente o "container"; valores via CLI/CI, fora do state
   6: ###############################################################################
   7:
   8: resource "aws_secretsmanager_secret" "redis_auth" {
   9:   #checkov:skip=CKV2_AWS_57:Rotacao do token Redis e manual (ElastiCache nao suporta rotacao nativa via Secrets Manager). Ver docs/LIMITATIONS.md.
  10:   name                    = "${var.name}/redis/auth-token"
  11:   description             = "Token AUTH do ElastiCache Redis"
  12:   kms_key_id              = var.kms_secrets_key_arn
  13:   recovery_window_in_days = var.secret_recovery_days
  14:
  15:   tags = var.tags
  16: }
  17:
  18: resource "aws_secretsmanager_secret_version" "redis_auth" {
  19:   secret_id     = aws_secretsmanager_secret.redis_auth.id
  20:   secret_string = random_password.redis.result
  21: }
  22:
  23: resource "aws_secretsmanager_secret" "app" {
  24:   #checkov:skip=CKV2_AWS_57:Chaves criptograficas de aplicacao (JWT/AES) seguem ciclo de rotacao proprio da aplicacao (PCI DSS 3.7.4).
  25:   for_each = toset(var.app_secret_names)
  26:
  27:   name                    = "${var.name}/app/${each.key}"
  28:   description             = "Segredo de aplicacao ${each.key} (valor definido fora do Terraform)"
  29:   kms_key_id              = var.kms_secrets_key_arn
  30:   recovery_window_in_days = var.secret_recovery_days
  31:
  32:   tags = var.tags
```

## Item 20

**Requisito:** 10.3.2 / 10.3.4

**Tema:** Proteção e integridade dos logs

### `modules/security-baseline/audit_bucket.tf`

Linhas 1–5:

```hcl
   1: ###############################################################################
   2: # Bucket de auditoria (CloudTrail + Config) - PCI DSS 10.3.x / 10.5.1
   3: ###############################################################################
   4:
   5: locals {
```

Linhas 7–14:

```hcl
   7:   audit_bucket_name   = "${var.name}-audit-${var.account_id}"
   8: }
   9:
  10: resource "aws_s3_bucket" "audit" {
  11:   #checkov:skip=CKV_AWS_18:Bucket de logs de auditoria; logging de acesso recursivo nao se aplica (CloudTrail data events cobrem o acesso).
  12:   #checkov:skip=CKV_AWS_144:Replicacao cross-region fora do escopo do laboratorio (ver docs/LIMITATIONS.md).
  13:   #checkov:skip=CKV2_AWS_62:Notificacoes de evento nao necessarias para o bucket de auditoria.
  14:   count = local.create_audit_bucket ? 1 : 0
```

Linhas 19–25:

```hcl
  19:   tags = merge(var.tags, { Name = local.audit_bucket_name, Purpose = "audit-logs" })
  20: }
  21:
  22: resource "aws_s3_bucket_ownership_controls" "audit" {
  23:   count = local.create_audit_bucket ? 1 : 0
  24:
  25:   bucket = aws_s3_bucket.audit[0].id
```

Linhas 29–35:

```hcl
  29:   }
  30: }
  31:
  32: resource "aws_s3_bucket_public_access_block" "audit" {
  33:   count = local.create_audit_bucket ? 1 : 0
  34:
  35:   bucket                  = aws_s3_bucket.audit[0].id
```

Linhas 39–45:

```hcl
  39:   restrict_public_buckets = true
  40: }
  41:
  42: resource "aws_s3_bucket_versioning" "audit" {
  43:   count = local.create_audit_bucket ? 1 : 0
  44:
  45:   bucket = aws_s3_bucket.audit[0].id
```

Linhas 49–55:

```hcl
  49:   }
  50: }
  51:
  52: resource "aws_s3_bucket_server_side_encryption_configuration" "audit" {
  53:   count = local.create_audit_bucket ? 1 : 0
  54:
  55:   bucket = aws_s3_bucket.audit[0].id
```

Linhas 64–70:

```hcl
  64:   }
  65: }
  66:
  67: resource "aws_s3_bucket_object_lock_configuration" "audit" {
  68:   count = local.create_audit_bucket && var.audit_bucket_object_lock ? 1 : 0
  69:
  70:   bucket = aws_s3_bucket.audit[0].id
```

Linhas 79–85:

```hcl
  79:   depends_on = [aws_s3_bucket_versioning.audit]
  80: }
  81:
  82: resource "aws_s3_bucket_lifecycle_configuration" "audit" {
  83:   count = local.create_audit_bucket ? 1 : 0
  84:
  85:   bucket = aws_s3_bucket.audit[0].id
```

Linhas 112–118:

```hcl
 112:   depends_on = [aws_s3_bucket_versioning.audit]
 113: }
 114:
 115: data "aws_iam_policy_document" "audit_bucket" {
 116:   count = local.create_audit_bucket ? 1 : 0
 117:
 118:   statement {
```

Linhas 144–156:

```hcl
 144:
 145:       principals {
 146:         type        = "Service"
 147:         identifiers = ["cloudtrail.amazonaws.com"]
 148:       }
 149:
 150:       condition {
 151:         test     = "StringEquals"
 152:         variable = "aws:SourceArn"
 153:         values   = ["arn:aws:cloudtrail:${var.region}:${var.account_id}:trail/${var.name}-trail"]
 154:       }
 155:     }
 156:   }
```

Linhas 162–172:

```hcl
 162:       sid       = "CloudTrailWrite"
 163:       effect    = "Allow"
 164:       actions   = ["s3:PutObject"]
 165:       resources = ["${aws_s3_bucket.audit[0].arn}/cloudtrail/AWSLogs/${var.account_id}/*"]
 166:
 167:       principals {
 168:         type        = "Service"
 169:         identifiers = ["cloudtrail.amazonaws.com"]
 170:       }
 171:
 172:       condition {
```

Linhas 178–184:

```hcl
 178:       condition {
 179:         test     = "StringEquals"
 180:         variable = "aws:SourceArn"
 181:         values   = ["arn:aws:cloudtrail:${var.region}:${var.account_id}:trail/${var.name}-trail"]
 182:       }
 183:     }
 184:   }
```

Linhas 234–240:

```hcl
 234:   }
 235: }
 236:
 237: resource "aws_s3_bucket_policy" "audit" {
 238:   count = local.create_audit_bucket ? 1 : 0
 239:
 240:   bucket = aws_s3_bucket.audit[0].id
```

### `modules/security-baseline/cloudtrail.tf`

Linhas 1–30:

```hcl
   1: ###############################################################################
   2: # CloudTrail (PCI DSS 10.2.1, 10.2.2, 10.3.4 - integridade dos logs)
   3: ###############################################################################
   4:
   5: resource "aws_cloudwatch_log_group" "trail" {
   6:   count = var.enable_cloudtrail ? 1 : 0
   7:
   8:   name              = "/aws/cloudtrail/${var.name}"
   9:   retention_in_days = var.log_retention_days
  10:   kms_key_id        = var.create_cmk ? aws_kms_key.this["logs"].arn : null
  11:
  12:   tags = var.tags
  13: }
  14:
  15: data "aws_iam_policy_document" "trail_assume" {
  16:   statement {
  17:     effect  = "Allow"
  18:     actions = ["sts:AssumeRole"]
  19:
  20:     principals {
  21:       type        = "Service"
  22:       identifiers = ["cloudtrail.amazonaws.com"]
  23:     }
  24:   }
  25: }
  26:
  27: data "aws_iam_policy_document" "trail_logs" {
  28:   count = var.enable_cloudtrail ? 1 : 0
  29:
  30:   statement {
```

Linhas 34–67:

```hcl
  34:   }
  35: }
  36:
  37: resource "aws_iam_role" "trail" {
  38:   count = var.enable_cloudtrail ? 1 : 0
  39:
  40:   name               = "${var.name}-cloudtrail-to-cwl"
  41:   assume_role_policy = data.aws_iam_policy_document.trail_assume.json
  42:
  43:   tags = var.tags
  44: }
  45:
  46: resource "aws_iam_role_policy" "trail" {
  47:   count = var.enable_cloudtrail ? 1 : 0
  48:
  49:   name   = "write-cloudtrail-logs"
  50:   role   = aws_iam_role.trail[0].id
  51:   policy = data.aws_iam_policy_document.trail_logs[0].json
  52: }
  53:
  54: resource "aws_cloudtrail" "this" {
  55:   #checkov:skip=CKV_AWS_252:Notificacao SNS tratada por EventBridge/alarmes (alerting.tf).
  56:   count = var.enable_cloudtrail ? 1 : 0
  57:
  58:   name                          = "${var.name}-trail"
  59:   s3_bucket_name                = aws_s3_bucket.audit[0].id
  60:   s3_key_prefix                 = "cloudtrail"
  61:   is_multi_region_trail         = true
  62:   include_global_service_events = true
  63:   enable_log_file_validation    = true
  64:   kms_key_id                    = var.create_cmk ? aws_kms_key.this["audit"].arn : null
  65:   cloud_watch_logs_group_arn    = "${aws_cloudwatch_log_group.trail[0].arn}:*"
  66:   cloud_watch_logs_role_arn     = aws_iam_role.trail[0].arn
  67:
```

## Item 23

**Requisito:** 10.7.2

**Tema:** Falhas de controles críticos detectadas

### `modules/security-baseline/alerting.tf`

Linhas 6–24:

```hcl
   6:   alerting_enabled = var.enable_alerting
   7:   trail_alarms     = var.enable_alerting && var.enable_cloudtrail
   8:
   9:   # Padrões de métricas sobre o CloudTrail (equivalentes aos controles CIS 4.x)
  10:   metric_filters = {
  11:     root-account-usage = "{ $.userIdentity.type = \"Root\" && $.userIdentity.invokedBy NOT EXISTS && $.eventType != \"AwsServiceEvent\" }"
  12:     unauthorized-api   = "{ ($.errorCode = \"*UnauthorizedOperation\") || ($.errorCode = \"AccessDenied*\") }"
  13:     console-no-mfa     = "{ ($.eventName = \"ConsoleLogin\") && ($.additionalEventData.MFAUsed != \"Yes\") && ($.userIdentity.type = \"IAMUser\") && ($.responseElements.ConsoleLogin = \"Success\") }"
  14:     iam-policy-change  = "{ ($.eventName = DeleteGroupPolicy) || ($.eventName = DeleteRolePolicy) || ($.eventName = DeleteUserPolicy) || ($.eventName = PutGroupPolicy) || ($.eventName = PutRolePolicy) || ($.eventName = PutUserPolicy) || ($.eventName = CreatePolicy) || ($.eventName = DeletePolicy) || ($.eventName = AttachRolePolicy) || ($.eventName = DetachRolePolicy) || ($.eventName = AttachUserPolicy) || ($.eventName = DetachUserPolicy) }"
  15:     security-group-chg = "{ ($.eventName = AuthorizeSecurityGroupIngress) || ($.eventName = AuthorizeSecurityGroupEgress) || ($.eventName = RevokeSecurityGroupIngress) || ($.eventName = RevokeSecurityGroupEgress) || ($.eventName = CreateSecurityGroup) || ($.eventName = DeleteSecurityGroup) }"
  16:     cloudtrail-config  = "{ ($.eventName = CreateTrail) || ($.eventName = UpdateTrail) || ($.eventName = DeleteTrail) || ($.eventName = StartLogging) || ($.eventName = StopLogging) }"
  17:     kms-key-disable    = "{ ($.eventSource = kms.amazonaws.com) && (($.eventName = DisableKey) || ($.eventName = ScheduleKeyDeletion)) }"
  18:   }
  19: }
  20:
  21: resource "aws_sns_topic" "alerts" {
  22:   count = local.alerting_enabled ? 1 : 0
  23:
  24:   name              = "${var.name}-security-alerts"
```

Linhas 27–33:

```hcl
  27:   tags = var.tags
  28: }
  29:
  30: data "aws_iam_policy_document" "alerts_topic" {
  31:   count = local.alerting_enabled ? 1 : 0
  32:
  33:   statement {
```

Linhas 52–65:

```hcl
  52:   }
  53: }
  54:
  55: resource "aws_sns_topic_policy" "alerts" {
  56:   count = local.alerting_enabled ? 1 : 0
  57:
  58:   arn    = aws_sns_topic.alerts[0].arn
  59:   policy = data.aws_iam_policy_document.alerts_topic[0].json
  60: }
  61:
  62: resource "aws_sns_topic_subscription" "email" {
  63:   count = local.alerting_enabled && var.alert_email != "" ? 1 : 0
  64:
  65:   topic_arn = aws_sns_topic.alerts[0].arn
```

Linhas 70–78:

```hcl
  70: # ----------------------- EventBridge -> SNS ----------------------------------
  71: locals {
  72:   event_rules = {
  73:     guardduty-high = jsonencode({
  74:       source        = ["aws.guardduty"]
  75:       "detail-type" = ["GuardDuty Finding"]
  76:       detail        = { severity = [{ numeric = [">=", 7] }] }
  77:     })
  78:     securityhub-failed-high = jsonencode({
```

Linhas 94–100:

```hcl
  94:   }
  95: }
  96:
  97: resource "aws_cloudwatch_event_rule" "security" {
  98:   for_each = local.alerting_enabled ? local.event_rules : {}
  99:
 100:   name          = "${var.name}-${each.key}"
```

Linhas 104–118:

```hcl
 104:   tags = var.tags
 105: }
 106:
 107: resource "aws_cloudwatch_event_target" "security" {
 108:   for_each = local.alerting_enabled ? local.event_rules : {}
 109:
 110:   rule = aws_cloudwatch_event_rule.security[each.key].name
 111:   arn  = aws_sns_topic.alerts[0].arn
 112: }
 113:
 114: # ----------------------- CloudTrail -> metric filters -> alarms --------------
 115: resource "aws_cloudwatch_log_metric_filter" "trail" {
 116:   for_each = local.trail_alarms ? local.metric_filters : {}
 117:
 118:   name           = "${var.name}-${each.key}"
```

Linhas 126–132:

```hcl
 126:   }
 127: }
 128:
 129: resource "aws_cloudwatch_metric_alarm" "trail" {
 130:   for_each = local.trail_alarms ? local.metric_filters : {}
 131:
 132:   alarm_name          = "${var.name}-${each.key}"
```

### `modules/security-baseline/config.tf`

Linhas 14–35:

```hcl
  14:     s3-public-read-prohibited = { id = "S3_BUCKET_PUBLIC_READ_PROHIBITED", params = "", pci = "1.4.2" }
  15:
  16:     # --- Criptografia em repouso (Req. 3) ---
  17:     rds-storage-encrypted    = { id = "RDS_STORAGE_ENCRYPTED", params = "", pci = "3.5.1" }
  18:     encrypted-volumes        = { id = "ENCRYPTED_VOLUMES", params = "", pci = "3.5.1" }
  19:     s3-sse-enabled           = { id = "S3_BUCKET_SERVER_SIDE_ENCRYPTION_ENABLED", params = "", pci = "3.5.1" }
  20:     redis-at-rest            = { id = "ELASTICACHE_REPL_GRP_ENCRYPTED_AT_REST", params = "", pci = "3.5.1" }
  21:     cwl-group-encrypted      = { id = "CLOUDWATCH_LOG_GROUP_ENCRYPTED", params = "", pci = "3.5.1" }
  22:     kms-key-rotation         = { id = "CMK_BACKING_KEY_ROTATION_ENABLED", params = "", pci = "3.7.4" }
  23:     kms-not-pending-deletion = { id = "KMS_CMK_NOT_SCHEDULED_FOR_DELETION", params = "", pci = "3.7.x" }
  24:
  25:     # --- Criptografia em trânsito (Req. 4) ---
  26:     s3-ssl-only      = { id = "S3_BUCKET_SSL_REQUESTS_ONLY", params = "", pci = "4.2.1" }
  27:     redis-in-transit = { id = "ELASTICACHE_REPL_GRP_ENCRYPTED_IN_TRANSIT", params = "", pci = "4.2.1" }
  28:     elb-https-only   = { id = "ELB_TLS_HTTPS_LISTENERS_ONLY", params = "", pci = "4.2.1" }
  29:
  30:     # --- Vulnerabilidades / aplicações públicas (Req. 6) ---
  31:     ecr-scan-enabled = { id = "ECR_PRIVATE_IMAGE_SCANNING_ENABLED", params = "", pci = "6.3.1" }
  32:     alb-waf-enabled  = { id = "ALB_WAF_ENABLED", params = "", pci = "6.4.2" }
  33:
  34:     # --- Identidade e acesso (Req. 7 / 8) ---
  35:     iam-password-policy = {
```

Linhas 45–66:

```hcl
  45:       })
  46:       pci = "8.3.6"
  47:     }
  48:     root-mfa             = { id = "ROOT_ACCOUNT_MFA_ENABLED", params = "", pci = "8.4.1" }
  49:     root-no-access-key   = { id = "IAM_ROOT_ACCESS_KEY_CHECK", params = "", pci = "7.2.x" }
  50:     iam-user-console-mfa = { id = "MFA_ENABLED_FOR_IAM_CONSOLE_ACCESS", params = "", pci = "8.4.2" }
  51:     iam-no-admin-policy  = { id = "IAM_POLICY_NO_STATEMENTS_WITH_ADMIN_ACCESS", params = "", pci = "7.2.2" }
  52:
  53:     # --- Logging e monitoramento (Req. 10) ---
  54:     cloudtrail-enabled    = { id = "CLOUD_TRAIL_ENABLED", params = "", pci = "10.2.1" }
  55:     cloudtrail-encrypted  = { id = "CLOUD_TRAIL_ENCRYPTION_ENABLED", params = "", pci = "10.3.2" }
  56:     cloudtrail-validation = { id = "CLOUD_TRAIL_LOG_FILE_VALIDATION_ENABLED", params = "", pci = "10.3.4" }
  57:     cloudtrail-to-cwl     = { id = "CLOUD_TRAIL_CLOUD_WATCH_LOGS_ENABLED", params = "", pci = "10.4.1" }
  58:     cwl-retention-365     = { id = "CW_LOGGROUP_RETENTION_PERIOD_CHECK", params = jsonencode({ MinRetentionTime = "365" }), pci = "10.5.1" }
  59:     rds-logging-enabled   = { id = "RDS_LOGGING_ENABLED", params = "", pci = "10.2.1" }
  60:     elb-logging-enabled   = { id = "ELB_LOGGING_ENABLED", params = "", pci = "10.2.1" }
  61:
  62:     # --- Detecção (Req. 11) e resiliência (Req. 12/WAF Reliability) ---
  63:     guardduty-enabled       = { id = "GUARDDUTY_ENABLED_CENTRALIZED", params = "", pci = "11.5.1" }
  64:     securityhub-enabled     = { id = "SECURITYHUB_ENABLED", params = "", pci = "11.5.x" }
  65:     rds-multi-az            = { id = "RDS_MULTI_AZ_SUPPORT", params = "", pci = "12.10.x" }
  66:     rds-deletion-protection = { id = "RDS_INSTANCE_DELETION_PROTECTION_ENABLED", params = "", pci = "12.10.x" }
```

Linhas 69–75:

```hcl
  69:   }
  70: }
  71:
  72: data "aws_iam_policy_document" "config_assume" {
  73:   statement {
  74:     effect  = "Allow"
  75:     actions = ["sts:AssumeRole"]
```

Linhas 87–93:

```hcl
  87:   }
  88: }
  89:
  90: data "aws_iam_policy_document" "config_delivery" {
  91:   count = var.enable_config ? 1 : 0
  92:
  93:   statement {
```

Linhas 119–125:

```hcl
 119:   }
 120: }
 121:
 122: resource "aws_iam_role" "config" {
 123:   count = var.enable_config ? 1 : 0
 124:
 125:   name               = "${var.name}-config-recorder"
```

Linhas 128–141:

```hcl
 128:   tags = var.tags
 129: }
 130:
 131: resource "aws_iam_role_policy_attachment" "config_managed" {
 132:   count = var.enable_config ? 1 : 0
 133:
 134:   role       = aws_iam_role.config[0].name
 135:   policy_arn = "arn:aws:iam::aws:policy/service-role/AWS_ConfigRole"
 136: }
 137:
 138: resource "aws_iam_role_policy" "config_delivery" {
 139:   count = var.enable_config ? 1 : 0
 140:
 141:   name   = "deliver-to-audit-bucket"
```

Linhas 143–149:

```hcl
 143:   policy = data.aws_iam_policy_document.config_delivery[0].json
 144: }
 145:
 146: resource "aws_config_configuration_recorder" "this" {
 147:   count = var.enable_config ? 1 : 0
 148:
 149:   name     = "${var.name}-recorder"
```

Linhas 155–161:

```hcl
 155:   }
 156: }
 157:
 158: resource "aws_config_delivery_channel" "this" {
 159:   count = var.enable_config ? 1 : 0
 160:
 161:   name           = "${var.name}-channel"
```

Linhas 169–175:

```hcl
 169:   depends_on = [aws_config_configuration_recorder.this, aws_s3_bucket_policy.audit]
 170: }
 171:
 172: resource "aws_config_configuration_recorder_status" "this" {
 173:   count = var.enable_config ? 1 : 0
 174:
 175:   name       = aws_config_configuration_recorder.this[0].name
```

Linhas 178–184:

```hcl
 178:   depends_on = [aws_config_delivery_channel.this]
 179: }
 180:
 181: resource "aws_config_config_rule" "managed" {
 182:   for_each = var.enable_config ? local.config_rules : {}
 183:
 184:   name        = "${var.name}-${each.key}"
```

## Item 25

**Requisito:** 11.5.1

**Tema:** Detecção de intrusão

### `modules/security-baseline/detection.tf`

Linhas 1–8:

```hcl
   1: ###############################################################################
   2: # Detecção: GuardDuty, Security Hub, Inspector (PCI DSS 5.x, 6.3.1, 11.3, 11.5)
   3: ###############################################################################
   4:
   5: resource "aws_guardduty_detector" "this" {
   6:   count = var.enable_guardduty ? 1 : 0
   7:
   8:   enable                       = true
```

Linhas 11–17:

```hcl
  11:   tags = var.tags
  12: }
  13:
  14: resource "aws_guardduty_detector_feature" "this" {
  15:   for_each = var.enable_guardduty ? toset(["S3_DATA_EVENTS", "EBS_MALWARE_PROTECTION", "RDS_LOGIN_EVENTS"]) : toset([])
  16:
  17:   detector_id = aws_guardduty_detector.this[0].id
```

Linhas 19–25:

```hcl
  19:   status      = "ENABLED"
  20: }
  21:
  22: resource "aws_guardduty_detector_feature" "runtime" {
  23:   count = var.enable_guardduty ? 1 : 0
  24:
  25:   detector_id = aws_guardduty_detector.this[0].id
```

Linhas 32–38:

```hcl
  32:   }
  33: }
  34:
  35: resource "aws_securityhub_account" "this" {
  36:   count = var.enable_securityhub ? 1 : 0
  37:
  38:   enable_default_standards = false
```

Linhas 41–61:

```hcl
  41:   depends_on = [aws_config_configuration_recorder_status.this]
  42: }
  43:
  44: resource "aws_securityhub_standards_subscription" "pci" {
  45:   count = var.enable_securityhub ? 1 : 0
  46:
  47:   standards_arn = "arn:aws:securityhub:${var.region}::standards/pci-dss/v/4.0.1"
  48:   depends_on    = [aws_securityhub_account.this]
  49: }
  50:
  51: resource "aws_securityhub_standards_subscription" "fsbp" {
  52:   count = var.enable_securityhub ? 1 : 0
  53:
  54:   standards_arn = "arn:aws:securityhub:${var.region}::standards/aws-foundational-security-best-practices/v/1.0.0"
  55:   depends_on    = [aws_securityhub_account.this]
  56: }
  57:
  58: resource "aws_inspector2_enabler" "this" {
  59:   count = var.enable_inspector ? 1 : 0
  60:
  61:   account_ids    = [var.account_id]
```

Linhas 63–69:

```hcl
  63: }
  64:
  65: # Scan avançado contínuo (Inspector) em todos os repositórios ECR da conta/região
  66: resource "aws_ecr_registry_scanning_configuration" "this" {
  67:   count = var.enable_inspector ? 1 : 0
  68:
  69:   scan_type = "ENHANCED"
```

## Item 28

**Requisito:** A1

**Tema:** Provedores multi-tenant

### `docs/LIMITATIONS.md`

Linhas 16–29:

```hcl
  16: | Item | Detalhe | Mitigação adotada |
  17: |---|---|---|
  18: | Token do Redis no state | `random_password` grava o valor no state | State em S3 com CMK, versionado, acesso restrito; evolução: *write-only attributes*/ephemeral resources |
  19: | ALB -> tarefa em HTTP | TLS fim-a-fim exige certificado na aplicação | Tráfego em subnets privadas, SG por referência; exceção `CKV_AWS_378` documentada |
  20: | Egress HTTPS `0.0.0.0/0` | Sem firewall de egress, não há allowlist por FQDN | Variável `egress_allowed_cidrs`; evolução: AWS Network Firewall |
  21: | Logs de ALB | Só SSE-S3 (não aceita SSE-KMS) | Exceção `CKV_AWS_145` documentada; bucket privado, SSL-only |
  22: | Plan JSON com valores "known after apply" | Políticas OPA não enxergam policies IAM com ARNs computados | Checkov (estático) cobre as policies; `terraform test` cobre posturas |
  23: | Recursos únicos por conta | GuardDuty/Config/Security Hub podem já existir | Flags por serviço; `terraform import` |
  24: | Rotação automática | Redis e segredos de aplicação sem rotação nativa | Processo manual / Lambda de rotação (trabalho futuro) |
  25: | Object Lock | Dificulta `destroy` do laboratório | Desligado por padrão (`audit_bucket_object_lock`) |
  26: | DNSSEC / query logging do Route 53 | Exigem recursos em us-east-1 e registrador | Fora do escopo; exceções documentadas |
  27: | ALB 80 -> 443 | Removido para evitar `0.0.0.0/0` na porta 80 | Conflito entre usabilidade e regra de scanner: discutir |
  28:
  29: ## 3. Falsos positivos / divergências entre ferramentas
```
