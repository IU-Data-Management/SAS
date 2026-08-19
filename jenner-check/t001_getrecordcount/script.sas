/* GetRecordCount.sas, verbatim from the repo (IU-Data-Management/SAS) */
%macro GetRecordCount(Dataset);

%local z1 z2 z3;

/*Check to make sure the dataset exists*/
%if %sysfunc(exist(&Dataset.)) %then %do;
	%let z1 = %sysfunc(open(&Dataset.));
	%let z2 = %sysfunc(attrn(&z1,nobs));
	%let z3 = %sysfunc(close(&z1));
	&z2
	%end;
/*If it does not, return a zero*/
%else 0

%mend GetRecordCount;

/* --- caller exercising the macro against a small mock dataset --- */
data patients;
    input patient_id $ visit_count;
    datalines;
P001 3
P002 5
P003 1
P004 7
P005 2
;
run;

data empty_ds;
    length x 8;
    stop;
run;

%put NOTE: patients has %GetRecordCount(patients) records.;
%put NOTE: empty_ds has %GetRecordCount(empty_ds) records.;
%put NOTE: nonexistent has %GetRecordCount(nonexistent) records.;

data _null_;
    n1 = %GetRecordCount(patients);
    n2 = %GetRecordCount(empty_ds);
    n3 = %GetRecordCount(nonexistent);
    put "RESULT: patients=" n1 " empty_ds=" n2 " nonexistent=" n3;
run;
