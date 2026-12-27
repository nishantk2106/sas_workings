/* Sample data standing in for Medical1-3.csv (PROC IMPORT of the three CSVs replaced by inline rows) */
data work.medical1;
 input patient visit outcome;
 datalines;
1 1 10
1 2 12
1 3 -5
2 1 20
2 2 30
2 3 15
3 1 8
3 2 14
3 3 22
;
run;
data work.medical2;
 length age $8;
 input patient age $;
 datalines;
1 52
2 ERROR
3 57
;
run;
data work.medical3;
 input visitnum day;
 datalines;
1 0
2 7
3 14
;
run;
proc print data=work.medical1;
run;
proc print data=work.medical2;
run;
proc print data=work.medical3;
run;

PROC TRANSPOSE DATA=work.medical3 OUT=work.medical4(drop=_NAME_);
    BY visitnum;
    copy visitnum;
RUN;

data work.medical4;
	set work.medical4;
	Day = COL1;
	Visit = _n_;
run;

proc sql;
create table work.medical as 
select medical1.patient,medical1.visit,outcome,medical2.age,medical4.Day
 from medical1,medical2,medical4 where medical1.patient=medical2.patient and
 medical4.visit=medical1.visit;
Quit;

proc print data=work.medical;
run;

proc freq data=work.medical;
tables patient visit outcome day age /nocum nopercent;
run;

data work.medical;
set work.medical;
if (outcome<0) or (outcome>27) then outcome=.;
else outcome=outcome;
if age>=50 and age<=59 then age=age;
else age=.;
run;

proc print data=work.medical;
run;

data work.medical;
set work.medical;
 n_age=age*1;  /*converting the age in character to numeric */
run;
proc means data=work.medical mean;
 var n_age;
run;

proc means data=work.medical mean;
where visit in (1,6,12);
var outcome;
run;
