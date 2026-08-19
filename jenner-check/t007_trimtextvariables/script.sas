/* TrimTextVariables macro from OnCoreMacros.sas, verbatim from the repo (IU-Data-Management/SAS) */
%macro TrimTextVariables (inp);

	*create a dataset CharVar that has the names, lengths, and formats of all of the character-type variables;
	proc contents data = &inp noprint
		out = CharVar (where = (type=2) keep = name type length format);
	run;

	*create a dataset that contains expressions that will be used below to find (1) the individual lengths of
	each observation of each character variable and (2) the maximum length for each variable, given #1;
	data CharVar2;
		length length_var length_expression max_expression $100;
		attrib format informat=$32.;
 		set CharVar;

  		varcount = _N_; *varcount is just the value of the observation number;

		length_var = compress('text_var_' || trim(varcount) || '_length');
 		length_expression = trim(length_var) || '=length(' || trim(name)||')';
 		max_expression = 'max(' || trim(length_var) || ') as ' || trim(name);

		if format in ('$', ' .', '') then format = '';
		else format = trim(format) || '.';
	run;

	*concatinate the expressions into macro variables that will be inserted below as text;
	proc sql noprint;
		select trim(length_expression) into: newvar separated by '; '
		from CharVar2;
		select trim(max_expression) into: maxvar separated by ', '
		from CharVar2;
	quit;

	*create a dataset that contains the original data and the lengths of each of the character variables;
	data VarLen ;
		set &inp;
		&newvar.;
	run;

	*select the maximum lengths from each of the length columns;
	proc sql noprint;
		create table maxx as
		select &maxvar.
		from VarLen ;
	quit;

	*transpose the data from MAXX so that one column contains the variable names and another contains the max
	length of each variable;
	proc transpose data=maxx
        out=maxx_t;
	run;

	*rename variables for the MERGE in MAXX_T3;
	data maxx_t2;
		set maxx_t;
		rename _name_ = name
			   col1 = max_length;
	run;

	*create a dataset with expressions for setting variable lengths and variable formats, based on the maximum
	length information we found above;
	data maxx_t3;
		length name $100 length_expression $100 format_expression $100;
 		merge maxx_t2 CharVar2 (keep = name format);
		by name;

 		if max_length < 1 then max_length = 1;

 		length_expression = trim(name) || ' $' || strip(put(max_length, best.));

		if format = '' then format = '$' || strip(put(max_length, best.)) || '.';

		format_expression = trim(name) || ' ' || trim(format);
	run;

	*concatinate the expressions into macro variables that will be inserted below as text;
	proc sql noprint ;
 		select strip(length_expression) into: newlen separated by ' '
 		from maxx_t3 ;

		select strip(format_expression) into: newformat separated by ' '
 		from maxx_t3 ;
	quit;

	*the AllVar dataset will be used to generate a list (as text) of the variables in the original dataset
	in the original order;
	proc contents data = &inp noprint short
		out = AllVar (keep = libname memname name varnum);
	run;

	proc sort data = AllVar; by varnum; run;

	*get the text list of variable names in order, then get the name of the original dataset for the proc
	datasets step below;
	proc sql noprint;
		select trim(name) into: varorder separated by ' '
		from AllVar;

		select memname into: dsname
		from AllVar;

		select libname into: dslib
		from AllVar;
	quit;

	*this dataset will have the same information as the original dataset, but with the new lengths and formats;
	options varlenchk=nowarn;  *since we will be shortening var lengths, turn off SAS warning;
	data new_formatted_inp;
		retain &varorder. ;
		length &newlen. ;
		format &newformat. ;
		set &dslib..&dsname.;
	run;
	options varlenchk=warn;;  *turn var length warnings back on;

	*update the original dataset using the newly created dataset;
	data &dslib..&dsname.;
		set new_formatted_inp;
	run;

	*delete all temp datasets created above;
	proc datasets memtype=data lib=work nolist;
		delete CharVar CharVar2 VarLen maxx maxx_t maxx_t2 maxx_t3 AllVar new_formatted_inp;
	quit;
	run;

%mend;

/* --- caller: shrink oversized char columns on a work dataset in place --- */
data study_roster;
    length subject_id $200 site_name $200;
    input subject_id $ site_name $ enrolled;
    datalines;
S001 IU 1
S002 IU 1
S003 Mayo 0
;
run;

%TrimTextVariables(study_roster);

proc contents data=study_roster noprint out=roster_vars(keep=name length);
run;

proc sort data=roster_vars; by name; run;

proc print data=roster_vars noobs;
run;

proc print data=study_roster noobs;
run;
