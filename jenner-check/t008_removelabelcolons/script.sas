/* RemoveLabelColons macro from OnCoreMacros.sas, verbatim from the repo (IU-Data-Management/SAS) */
%macro RemoveLabelColons (DatasetName);

	* Get the list of all variables and their labels in the dataset;
	proc contents data = &DatasetName. noprint
		out = DataSetVariables (keep = NAME LABEL);
	run;

	* If a label ends in a :, create a new label without it, then create an equality statement
	  to reset the label below;
	data DataSetVariables2;
		set DataSetVariables;

		if LABEL ne '' then do;
			if substr(LABEL,length(LABEL),1) = ':' then do;
				NEWLABEL = substr(LABEL,1,length(LABEL)-1);
				EQUALITYSTMT = strip(NAME) || ' = "' || strip(NEWLABEL) || '"';
			end;
		end;
	run;

	* Gather all equality statements into a macro text variable;
	proc sql number noprint;
		select trim(EQUALITYSTMT) into :RelabelingStmts separated by ' '
		from DataSetVariables2;
	quit;

	* Apply the renaming statements;
	data &DatasetName.;
		set &DatasetName.;
		label &RelabelingStmts.;
	run;

	* Delete all temp datasets created above;
	proc datasets memtype=data lib=work nolist;
		delete DataSetVariables DataSetVariables2;
	quit; run;

%mend;

/* --- caller: labels imported from OnCore forms often end in a trailing colon --- */
data form_data;
    length subject_id $10 race $20;
    label subject_id = "Subject ID:"
          race = "Race:";
    input subject_id $ race $;
    datalines;
S001 White
S002 Asian
;
run;

%RemoveLabelColons(form_data);

proc contents data=form_data noprint out=form_labels(keep=name label);
run;

proc sort data=form_labels; by name; run;

proc print data=form_labels noobs;
run;
