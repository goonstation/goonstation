//CONTENTS:
//Generic records
//Security records
//Medical records
//Bank records

/datum/computer/file/pda_program/records
	var/mode = 0
	var/datum/db_record/active1 = null //General
	var/datum/db_record/active2 = null //Security/Medical/Whatever

//To-do: editing arrest status/etc from pda.
/datum/computer/file/pda_program/records/security
	name = "Security Records"
	size = 8

	return_text()
		if(..())
			return

		var/dat = src.return_text_header()

		switch(src.mode)
			if(0)
				dat += "<h4>Security Record List</h4>"

				var/datum/computer/file/db/general_db = global.data_core.get_db(DB::GENERAL)
				if (!istype(general_db))
					dat += general_db
				else
					for (var/datum/db_record/personnel/general/R as anything in general_db.records)
						dat += "<a href='byond://?src=\ref[src];select_rec=\ref[R]'>[R["id"]]: [R["name"]]<br>"

				dat += "<br>"

			if(1)

				dat += "<h4>Security Record</h4>"

				dat += "<a href='byond://?src=\ref[src];mode=0'>Back</a><br>"

				var/datum/computer/file/db/general_db = global.data_core.get_db(DB::GENERAL)
				if (!istype(general_db))
					dat += general_db
				else if (istype(src.active1, /datum/db_record) && general_db.has_record(src.active1))
					dat += "Full Name: [src.active1["full_name"]] ID: [src.active1["id"]]<br>"
					dat += "Sex: [src.active1["sex"]]<br>"
					dat += "Pronouns: [src.active1["pronouns"]]<br>"
					dat += "Age: [src.active1["age"]]<br>"
					dat += "Fingerprint (R): [src.active1["fprint_r"]]<br>"
					dat += "Fingerprint (L): [src.active1["fprint_l"]]<br>"
					dat += "DNA: [src.active1["dna"]]<br>"
					dat += "Physical Status: [src.active1["p_stat"]]<br>"
					dat += "Mental Status: [src.active1["m_stat"]]<br>"
				else
					dat += "<b>Record Lost!</b><br>"

				dat += "<br>"

				dat += "<h4>Security Data</h4>"
				var/datum/computer/file/db/security_db = global.data_core.get_db(DB::GENERAL)
				if (!istype(security_db))
					dat += security_db
				else if (istype(src.active2, /datum/db_record) && security_db.has_record(src.active2))
					dat += "Criminal Status: [src.active2["criminal"]]<br>"
					dat += "SecHUD Flag: [src.active2["sec_flag"]]<br>"

					dat += "Minor Crimes: [src.active2["mi_crim"]]<br>"
					dat += "Details: [src.active2["mi_crim_d"]]<br><br>"

					dat += "Major Crimes: [src.active2["ma_crim"]]<br>"
					dat += "Details: [src.active2["ma_crim_d"]]<br><br>"

					dat += "Important Notes:<br>"
					dat += "[src.active2["notes"]]"
				else
					dat += "<b>Record Lost!</b><br>"

				dat += "<br>"

		return dat

	Topic(href, href_list)
		if(..())
			return

		if(href_list["mode"])
			var/newmode = text2num_safe(href_list["mode"])
			src.mode = max(newmode, 0)

		else if(href_list["select_rec"])
			var/datum/db_record/personnel/general/R = locate(href_list["select_rec"])
			if (istype(R))
				src.active1 = R
				src.active2 = global.data_core.get_security_record(R["name"])
				src.mode = 1

		src.master.add_fingerprint(usr)
		src.master.updateSelfDialog()
		return

/datum/computer/file/pda_program/records/medical
	name = "Medical Records"
	size = 8

	return_text()
		if(..())
			return

		var/dat = src.return_text_header()

		switch(src.mode)
			if(0)

				dat += "<h4>Medical Record List</h4>"

				var/datum/computer/file/db/general_db = global.data_core.get_db(DB::GENERAL)
				if (!istype(general_db))
					dat += general_db
				else
					for (var/datum/db_record/personnel/general/R as anything in general_db.records)
						dat += "<a href='byond://?src=\ref[src];select_rec=\ref[R]'>[R["id"]]: [R["name"]]<br>"
				dat += "<br>"

			if(1)

				dat += "<h4>Medical Record</h4>"

				dat += "<a href='byond://?src=\ref[src];mode=0'>Back</a><br>"

				var/datum/computer/file/db/general_db = global.data_core.get_db(DB::GENERAL)
				if (!istype(general_db))
					dat += general_db
				else if (istype(src.active1, /datum/db_record) && general_db.has_record(src.active1))
					dat += "Full Name: [src.active1["full_name"]] ID: [src.active1["id"]]<br>"
					dat += "Sex: [src.active1["sex"]]<br>"
					dat += "Pronouns: [src.active1["pronouns"]]<br>"
					dat += "Age: [src.active1["age"]]<br>"
					dat += "Fingerprint (R): [src.active1["fprint_r"]]<br>"
					dat += "Fingerprint (L): [src.active1["fprint_l"]]<br>"
					dat += "DNA: [src.active1["dna"]]<br>"
					dat += "Physical Status: [src.active1["p_stat"]]<br>"
					dat += "Mental Status: [src.active1["m_stat"]]<br>"
				else
					dat += "<b>Record Lost!</b><br>"

				dat += "<br>"

				dat += "<h4>Medical Data</h4>"
				var/datum/computer/file/db/medical_db = global.data_core.get_db(DB::MEDICAL)
				if (!istype(medical_db))
					dat += medical_db
				else if (istype(src.active2, /datum/db_record) && medical_db.has_record(src.active2))
					dat += "Current Health: [src.active2["h_imp"]]<br><br>"

					dat += "Blood Type: [src.active2["blood_type"]]<br><br>"

					dat += "Minor Disabilities: [src.active2["mi_dis"]]<br>"
					dat += "Details: [src.active2["mi_dis_d"]]<br><br>"

					dat += "Major Disabilities: [src.active2["ma_dis"]]<br>"
					dat += "Details: [src.active2["ma_dis_d"]]<br><br>"

					dat += "Allergies: [src.active2["alg"]]<br>"
					dat += "Details: [src.active2["alg_d"]]<br><br>"

					dat += "Current Diseases: [src.active2["cdi"]]<br>"
					dat += "Details: [src.active2["cdi_d"]]<br><br>"

					dat += "Cloner Defects: [src.active2["cl_def"]]<br>"
					dat += "Details: [src.active2["cl_def_d"]]<br><br>"

					dat += "Important Notes: [src.active2["notes"]]<br>"
				else
					dat += "<b>Record Lost!</b><br>"

				dat += "<br>"

		return dat

	Topic(href, href_list)
		if(..())
			return

		if(href_list["mode"])
			var/newmode = text2num_safe(href_list["mode"])
			src.mode = max(newmode, 0)

		else if(href_list["select_rec"])
			var/datum/db_record/personnel/general/R = locate(href_list["select_rec"])
			if (istype(R))
				src.active1 = R
				src.active2 = global.data_core.get_medical_record(R["name"])
				src.mode = 1

		src.master.add_fingerprint(usr)
		src.master.updateSelfDialog()
		return

/datum/computer/file/pda_program/records/bank
	name = "Bank Records"
	size = 8

	return_text()
		if(..())
			return

		var/dat = src.return_text_header()

		switch(src.mode)
			if(0)

				dat += "<h4>Bank Record List</h4>"

				var/datum/computer/file/db/general_db = global.data_core.get_db(DB::GENERAL)
				if (!istype(general_db))
					dat += general_db
				else
					for (var/datum/db_record/personnel/general/R as anything in general_db.records)
						dat += "<a href='byond://?src=\ref[src];select_rec=\ref[R]'>[R["id"]]: [R["name"]]<br>"

				dat += "<br>"

			if(1)

				dat += "<h4>Bank Record</h4>"

				dat += "<a href='byond://?src=\ref[src];mode=0'>Back</a><br>"

				var/datum/computer/file/db/general_db = global.data_core.get_db(DB::GENERAL)
				if (!istype(general_db))
					dat += general_db
				else if (istype(src.active1, /datum/db_record) && general_db.has_record(src.active1))
					dat += "Full Name: [src.active1["full_name"]] ID: [src.active1["id"]]<br>"
					dat += "Sex: [src.active1["sex"]]<br>"
					dat += "Pronouns: [src.active1["pronouns"]]<br>"
					dat += "Age: [src.active1["age"]]<br>"
					dat += "Fingerprint (R): [src.active1["fprint_r"]]<br>"
					dat += "Fingerprint (L): [src.active1["fprint_l"]]<br>"
					dat += "DNA: [src.active1["dna"]]<br>"
					dat += "Physical Status: [src.active1["p_stat"]]<br>"
					dat += "Mental Status: [src.active1["m_stat"]]<br>"
				else
					dat += "<b>Record Lost!</b><br>"

				dat += "<br>"

				dat += "<h4>Bank Data</h4>"
				var/datum/computer/file/db/bank_db = global.data_core.get_db(DB::BANK)
				if (!istype(bank_db))
					dat += bank_db
				else if (istype(src.active2, /datum/db_record) && bank_db.has_record(src.active2))
					dat += "Wage: [src.active2["wage"]][CREDIT_SIGN]<br>"
					dat += "Current Money: [src.active2["current_money"]][CREDIT_SIGN]<br>"
					dat += "Unionized: [src.active2["unionized"]]<br>"
					dat += "Important Notes: [src.active2["notes"]]<br>"
				else
					dat += "<b>Record Lost!</b><br>"

				dat += "<br>"

		return dat

	Topic(href, href_list)
		if(..())
			return

		if(href_list["mode"])
			var/newmode = text2num_safe(href_list["mode"])
			src.mode = max(newmode, 0)

		else if(href_list["select_rec"])
			var/datum/db_record/personnel/general/R = locate(href_list["select_rec"])
			if (istype(R))
				src.active1 = R
				src.active2 = global.data_core.get_bank_record(R["name"])
				src.mode = 1

		src.master.add_fingerprint(usr)
		src.master.updateSelfDialog()
		return
