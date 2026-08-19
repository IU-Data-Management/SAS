/* OpenLogList.sas + SaveLogList.sas, verbatim from the repo (IU-Data-Management/SAS) */
%macro openLogList(finalFlag);
	%if &finalFlag = 1 %then %do;
		PROC PRINTTO PRINT=PRINT LOG=LOG;
		run;
		dm "fslist outlog;";
		dm "fslist outlst;";
	%end;
%mend;

%macro saveLogList(finalFlag);
	%if &finalFlag = 1 %then %do;
		proc printto print=outlst
					log=outlog
					new;
	 	run;
	%end;
	%else %do;
		PROC PRINTTO PRINT=PRINT LOG=LOG;
		run;
	%end;
%mend;

/* --- caller: route log/list to filerefs, print something, then restore printto to default --- */
filename outlog "./outlog.log";
filename outlst "./outlst.lst";

%saveLogList(1);

data test_data;
    input id value;
    datalines;
1 10
2 20
3 30
;
run;

proc print data=test_data noobs;
run;

%saveLogList(0);

%put NOTE: printto restored to default destinations.;

/* Prove the redirected PROC PRINT actually landed in outlst by reading it back
   through the normal log/output channel (PROC PRINTTO's own destinations are
   invisible to the runner, since only the default log/listing are captured). */
data _null_;
    infile outlst;
    input;
    put "OUTLST_LINE: " _infile_;
run;
