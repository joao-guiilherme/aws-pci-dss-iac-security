package main

import rego.v1

test_rds_without_encryption_is_denied if {
    plan := {
        "resource_changes": [{
            "address": "aws_db_instance.example",
            "mode": "managed",
            "type": "aws_db_instance",
            "change": {
                "actions": ["create"],
                "after": {
                    "storage_encrypted": false,
                    "publicly_accessible": false,
                    "multi_az": true,
                    "replicate_source_db": null
                }
            }
        }]
    }

    violations := deny with input as plan

    count(violations) == 1
    "[PCI 3.5.1] aws_db_instance.example: RDS sem criptografia em repouso" in violations
}

test_rds_with_encryption_is_accepted if {
    plan := {
        "resource_changes": [{
            "address": "aws_db_instance.example",
            "mode": "managed",
            "type": "aws_db_instance",
            "change": {
                "actions": ["create"],
                "after": {
                    "storage_encrypted": true,
                    "publicly_accessible": false,
                    "multi_az": true,
                    "replicate_source_db": null
                }
            }
        }]
    }

    violations := deny with input as plan

    count(violations) == 0
}
