/* FlagOutliers.sas, verbatim from the repo (IU-Data-Management/SAS) */
%Macro FlagOutliers(Dataset,Var,IDVars,GroupVars,StdDev,OutDataset);
/*Check to make sure the dataset exists*/
%if %sysfunc(exist(&Dataset.)) = 0 %then %do;
	%put ERROR: Dataset &dataset. does not exist.  Aborting.;
	%goto quit;
	%end;

%local i j k lvarcount gvarcount;
%let i = 0;
%let j = 0;
%let k = 0;
%let l = 0;

%let varcount = 0;
%let varcount = %eval(%sysfunc(countc(&IDVars.,%str( )))+1);

%let gvarcount = 0;
%let gvarcount = %eval(%sysfunc(countc(&GroupVars.,%str( )))+1);

	title1 "Records from Dataset &Dataset. with &Var. outside &StdDev. standard deviation(s) from the mean";

%if &GroupVars ne %str( ) %then %do;
	title2 "(Grouped by &GroupVars.)";
	%end;

proc sql;
	%if &OutDataset. ne %str( ) %then %do;
		create table &OutDataset. as %end;
	select distinct %do i = 1 %to &Varcount.;
		%scan(&IDVars.,&i.,%str( )), %end; &var.,
		%if &GroupVars. ne %str( ) %then %do;
			%do l = 1 %to &gvarcount.; %scan(&GroupVars.,&l.,%str( )) , %end;
			%end;
		"&Dataset" as DatasetName format = $32.,
		mean(&var.) as mean_&var., std(&var.) as std_&var.
	from &Dataset.
		%if &GroupVars. ne %str( ) %then %do;
		group by %do j = 1 %to &GVarcount.;
			%scan(&GroupVars.,&j.,%str( )) %if &j.<&GVarcount. %then %do; , %end; %end;
			%end;
		having &var. < (calculated mean_&var. - &StdDev.*calculated std_&var.) or
				&var. > (calculated mean_&var. + &StdDev.*calculated std_&var.)
		order by %do k = 1 %to &Varcount.;
			%scan(&IDVars.,&k.,%str( )) %if &k.<&Varcount. %then %do; , %end; %end;
	;
quit;

title1 "";
title2 "";

%quit:
%mend;

/* --- caller exercising the macro against a small mock lab-values dataset --- */
data labresults;
    input subject_id $ site $ glucose;
    datalines;
S001 A 95
S002 A 102
S003 A 98
S004 A 88
S005 A 250
S006 B 91
S007 B 105
S008 B 5
S009 B 99
S010 B 100
;
run;

%FlagOutliers(Dataset=labresults, Var=glucose, IDVars=subject_id, GroupVars=site, StdDev=1.5, OutDataset=outliers_out);

proc print data=outliers_out noobs;
run;
