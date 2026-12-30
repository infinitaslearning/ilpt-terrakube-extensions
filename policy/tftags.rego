package terraform.analysis

import input as tfplan

########################
# Parameters for Policy
########################

opco_abbreviations := ["PU","NU","IL","IM","LI","LL","DB"]
team_abbreviations := ["ccc","pe","he","se","da","sims","ecom","integ","pro","oda","lx","umc","ebook","shared","prof","ateam","code","cx","dx","eex","disco","ri"]
dtap_abbreviations := ["dev","acc","tst","stg","prd","shared","nonprd","local"]
segment_abbreviations := ["itops","pe","he","se","da","sims","ecom","integ","pro","oda","lx","finops","ilpt","map","cbo","lp","tc","ri"]
tag_resource_ignorelist := ["azurerm_app_service_managed_certificate","azurerm_app_service_certificate","azurerm_key_vault_certificate","azurerm_automation_runtime_environment","azurerm_key_vault_secret","azurerm_private_endpoint","azurerm_monitor_autoscale_setting","clickhouse_postgres_service","azurerm_private_dns_a_record"]

#########
# Policy
#########

all_resources := [res | res := input.resource_changes[_]; res.change.actions[_] != "delete"]


#first check to see if it is missing all tags
missingAllTags := [res |
		some res in all_resources
		res.change.after.tags == {}
		not res.type in tag_resource_ignorelist
]

#check DTAP tags
notalloweddtap := [res |
		some res in all_resources
		not res.change.after.tags["DTAP"] in dtap_abbreviations
		not res.type in tag_resource_ignorelist
	]

missingdtap := [res |
		some res in all_resources
		not "DTAP" in object.keys(res.change.after.tags) 
		not res.type in tag_resource_ignorelist
]

#checking opco tags
notallowedopco := [res |
		some res in all_resources
		not res.change.after.tags["Opco"] in opco_abbreviations
	]

missingopco := [res |
		some res in all_resources
		not "Opco" in object.keys(res.change.after.tags) 
		not res.type in tag_resource_ignorelist
]

#checking team tags
notallowedteam := [res |
		some res in all_resources
		not res.change.after.tags["Team"] in team_abbreviations 
		not res.type in tag_resource_ignorelist
	]

missingteam := [res |
		some res in all_resources
		not "Team" in object.keys(res.change.after.tags) 
		not res.type in tag_resource_ignorelist
]

#checking Segment tags
notallowedsegment := [res |
		some res in all_resources
		not res.change.after.tags["Segment"] in segment_abbreviations
		not res.type in tag_resource_ignorelist
	]

missingsegment := [res |
		some res in all_resources
		not "Segment" in object.keys(res.change.after.tags) 
		not res.type in tag_resource_ignorelist
]

missingrelated := [res |
		some res in all_resources
		not "Related" in object.keys(res.change.after.tags) 
		not res.type in tag_resource_ignorelist
]

missingsourcerepository := [res |
		some res in all_resources
		not "Source_repository" in object.keys(res.change.after.tags) 
		not res.type in tag_resource_ignorelist
]

#NOW check the values and give message back.
checktags[msg] if {
	some res in notalloweddtap
	msg := sprintf("dtap %s is not allowed on %s. valid values are %s.",[res.change.after.tags["DTAP"] ,res.address, dtap_abbreviations])
	value := true
}

checktags[msg] if {
	some res in missingdtap
	msg := sprintf("DTAP tag missing on %s",[res.address])
	value := true
}

checktags[msg] if {
	some res in missingAllTags
	msg := sprintf("All tags missing on %s",[res.address])
	value := true
}

checktags[msg] if {
	some res in notallowedopco
	msg := sprintf("opco %s is not allowed on %s. valid values are %s.",[res.change.after.tags["Opco"] ,res.address, opco_abbreviations])
	value := true
}

checktags[msg] if {
	some res in missingopco
	msg := sprintf("Opco tag missing on %s",[res.address])
	value := true
}

checktags[msg] if {
	some res in notallowedteam
	msg := sprintf("Team %s is not allowed on %s. valid values are %s.",[res.change.after.tags["Team"] ,res.address, team_abbreviations])
	value := true
}

checktags[msg] if {
	some res in missingteam
	msg := sprintf("Team tag missing on %s",[res.address])
	value := true
}

checktags[msg] if {
	some res in notallowedsegment
	msg := sprintf("Segment %s is not allowed on %s. valid values are %s.",[res.change.after.tags["Segment"] ,res.address, segment_abbreviations])
	value := true
}

checktags[msg] if {
	some res in missingsegment
	msg := sprintf("Segment tag missing on %s",[res.address])
	value := true
}

checktags[msg] if {
	some res in missingrelated
	msg := sprintf("Related tag missing on %s",[res.address])
	value := true
}

checktags[msg] if {
	some res in missingsourcerepository
	msg := sprintf("Source_repository tag missing on %s",[res.address])
	value := true
}