/* sortuni.sas — checks a dataset for duplicate keys
   and reports them (or confirms uniqueness).
   Mock data replaces dataprot.tmm_p from the original call. */

%macro sortuni(source=,varlst=);
proc sort data=&source out=tmp dupout=tmp2 nodupkey;
	by &varlst;
run;

data _null_;
	call symput('obscnt',0);
	set tmp2;
	call symput('obscnt',_n_);
	stop;
run;

%if %sysfunc(exist(tmp2)) ne 0 and &obscnt ne 0 %then
	%do;
	title "Duplicated values were found in Source Data &source as following";
	proc print data=tmp2 (obs=10);
	run;
	%end;
%else
	%do;
	data _null_;
		title "Dataset &source can be sorted by varlst without duplicated record";
		file print;
		put _page_;
		put "Variables (&varlst) Sort dataset successfully";
	run;
	%end;
%mend;

/* Mock dataset with deliberate duplicate key */
data study_mock;
  length pt $12 cpevent $20;
  input pt $ cpevent $ actevent repeatsn;
  datalines;
10011001 ADVERSE_EVENT  1 1
10011001 ADVERSE_EVENT  1 1
10021002 DOSE_CHANGE    2 1
10021002 DOSE_CHANGE    2 2
10031003 ADVERSE_EVENT  1 1
10041004 SCREEN_FAIL    3 1
10051005 DOSE_CHANGE    2 1
;
run;

title "--- Check with duplicate keys (expect duplicate report) ---";
%sortuni(source=study_mock, varlst=%str(pt cpevent actevent repeatsn));

/* Clean dataset — no duplicates */
data study_clean;
  length pt $12 cpevent $20;
  input pt $ cpevent $ actevent repeatsn;
  datalines;
10011001 ADVERSE_EVENT  1 1
10021002 DOSE_CHANGE    2 1
10031003 ADVERSE_EVENT  1 1
10041004 SCREEN_FAIL    3 1
10051005 DOSE_CHANGE    2 1
;
run;

title "--- Check with unique keys (expect success message) ---";
%sortuni(source=study_clean, varlst=%str(pt cpevent actevent repeatsn));
