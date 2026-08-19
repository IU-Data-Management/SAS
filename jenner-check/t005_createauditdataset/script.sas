/* GetProgramName.sas + CreateAuditDataset.sas, verbatim from the repo (IU-Data-Management/SAS) */
%Macro GetProgramName;

/*If Running in batch mode, can use sysin*/

%if %quote(%sysfunc(getoption(sysin))) ne %then %sysfunc(getoption(sysin));

/*If running in interactive mode, use sas_execfilepath system variable*/

%else %if %quote(%sysfunc(sysget(sas_execfilepath))) ne
	%then %quote(%sysfunc(sysget(sas_execfilepath)));

/*If all else fails, just say "Program Name not Found"*/

%else Program Name Not Found;

%mend GetProgramName;

%Macro CreateAuditDataset(AuditDataset);
	Data &AuditDataset.;
		format ProgramName $500. CreatedTime datetime20.
			User Computer $100.;
		ProgramName = "%GetProgramName";
		CreatedTime = datetime();
		user = "%sysget(username)";
		Computer = "%sysget(computername)";
	run;
%mend;

/* --- caller exercising both macros together --- */
%CreateAuditDataset(Audit);

data _null_;
    set Audit;
    put "AUDIT ProgramName=" ProgramName;
    put "AUDIT User=" User;
    put "AUDIT Computer=" Computer;
run;

proc contents data=Audit noprint out=audit_vars(keep=name type length);
run;

proc sort data=audit_vars; by name; run;

proc print data=audit_vars noobs;
run;
