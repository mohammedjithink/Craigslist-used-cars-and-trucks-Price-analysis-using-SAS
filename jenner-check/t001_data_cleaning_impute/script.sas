/* Adapted from BUAN6337_PROJECT_GROUP 3.sas (mohammedjithink/Craigslist-used-cars-and-trucks-
   Price-analysis-using-SAS). The original PROC IMPORT reads a Craigslist used-car listing CSV
   from a hardcoded local path (E:\...\usedcars.csv, ~450k rows, Kaggle craigslist-carstrucks-data
   schema). Here that CSV is replaced with a small inline sample carrying the same columns the
   original script operates on. Every step below the import - the column drops, the price=0 and
   all-missing row deletes, the missing-value checks, and the median/mean imputation - is the
   author's own logic, unmodified. */

data work.project;
  infile datalines dsd truncover;
  input id price year manufacturer :$20. model :$20. condition :$10.
        cylinders :$14. fuel :$10. odometer title_status :$10.
        transmission :$10. drive :$4. size :$12. type :$10. region :$20.;
  datalines;
1,15500,2013,ford,f150,good,6 cylinders,gas,98000,clean,automatic,4wd,full-size,truck,dallas
2,8995,2010,toyota,camry,fair,4 cylinders,gas,142000,clean,automatic,fwd,mid-size,sedan,austin
3,0,2015,honda,civic,good,4 cylinders,gas,60000,clean,manual,fwd,compact,sedan,houston
4,21999,2018,chevrolet,silverado,excellent,8 cylinders,gas,45000,clean,automatic,4wd,full-size,truck,dallas
5,4500,.,ford,focus, ,4 cylinders,gas,.,clean, , ,mid-size, ,dallas
6,12300,2012,nissan,altima,good, ,gas,88000,clean,automatic,fwd,mid-size,sedan,austin
7,26500,2019,ram,1500,excellent,8 cylinders,diesel,30000,clean,automatic,4wd,full-size,truck,houston
8,0,.,., , , , ,.,clean, , , , ,dallas
9,9800,2011,jeep,wrangler,good,6 cylinders,gas,105000,clean,manual,4wd,mid-size,SUV,austin
10,17250,2016,subaru,outback,good,6 cylinders,gas,72000,clean,automatic,4wd,mid-size,SUV,dallas
11,6200,2009,ford,taurus,fair, ,gas,160000,clean,automatic,fwd,mid-size,sedan,houston
12,31500,2020,gmc,sierra,excellent,8 cylinders,gas,15000,clean,automatic,4wd,full-size,truck,austin
13,3200,2005,chevrolet,malibu,fair,4 cylinders,gas,190000,salvage,automatic,fwd,mid-size,sedan,dallas
14,14800,2014,honda,accord,good,4 cylinders,gas,95000,clean,automatic,fwd,mid-size,sedan,houston
15,19999,2017,toyota,tacoma,excellent,6 cylinders,gas,50000,clean,automatic,4wd,mid-size,truck,austin
16,0,2016,ford,fusion,good,4 cylinders,gas,68000,clean,automatic,fwd, ,sedan,dallas
17,8700,2008,dodge,ram,fair,8 cylinders,gas,175000,rebuilt,automatic,4wd,full-size,truck,austin
18,23800,2019,jeep,grand cherokee,excellent,6 cylinders,gas,28000,clean,automatic,4wd,mid-size,SUV,houston
19,5100,2007,honda,civic,fair,4 cylinders,gas,150000,clean,manual,fwd,compact,sedan,dallas
20,16400,2015,ford,explorer,good,6 cylinders,gas,80000,clean,automatic,4wd,mid-size,SUV,austin
;
run;

*drop unnecessary variables from the dataset;
Proc sql;
Alter table WORK.PROJECT
DROP region;
quit;

*remove the rows where price=0;
Proc sql;
delete from  WORK.PROJECT
where price = 0 ;
quit;

*remove the rows that all major variables with no value;
Proc sql;
delete from  WORK.PROJECT
where year= . AND odometer =. and manufacturer=" "  and model=" " and condition=" " and cylinders=" " and fuel=" " and transmission= " ";
quit;

*find the missing values for numeric data;
proc means data = WORK.PROJECT n nmiss;
var _numeric_;
run;

*impute the time with median of time variable;
proc stdize data=WORK.PROJECT out=project_new method=median reponly;
   var year ;
run;

*check again if the number of missing values of time is zero now after imputing;
proc means data = project_new n nmiss;
  var _numeric_;
run;

*sort the year variable;
proc sort data=project_new;
   by year;
run;

*impute the values of odometer with mean of odometer grouped by year;
proc stdize data=project_new out=project_new1 method=mean reponly;
   var odometer ;
by year;
run;

*check if all the numeric values are imputed;
proc means data = project_new1 n nmiss ;
  var _numeric_;
run;

*drop id column;
proc sql;
alter table project_new1 drop id;
quit;

***impute categorical variables;

*drop model variable;
PROC SQL;
ALTER TABLE project_new1 DROP model;
QUIT;

*impute manufacturer variable;
Data project_new1;
set project_new1;
if (manufacturer=" ") then manufacturer = "missing";
run;

*impute condition variable;
Data project_new1;
set project_new1;
if (condition=" ") then condition="good";
run;

*impute cylinders variable;
Data project_new1;
set project_new1;
if (cylinders =" ") then cylinders="6 cylinders";
run;

*impute title_status variable;
Data project_new1;
set project_new1;
if (title_status =" ") then title_status="clean";
run;

*impute transimssion variable;
Data project_new1;
set project_new1;
if (transmission =" ") then transmission= "automatic" ;
run;

*impute drive variable;
Data project_new1;
set project_new1;
if (drive=" ") then drive= "4wd" ;
run;

*impute size variable;
Data project_new1;
set project_new1;
if (size=" ") then size= "  full-size" ;
run;

*impute type variable;
Data project_new1;
set project_new1;
if (type=" ") then type= "SUV" ;
run;

*final check - print the cleaned, imputed dataset;
proc print data=project_new1 noobs;
run;
