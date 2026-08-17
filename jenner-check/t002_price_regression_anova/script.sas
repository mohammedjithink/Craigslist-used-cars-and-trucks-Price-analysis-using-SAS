/* Adapted from BUAN6337_PROJECT_GROUP 3.sas (mohammedjithink/Craigslist-used-cars-and-trucks-
   Price-analysis-using-SAS). This is the back half of the author's pipeline: after cleaning and
   imputing the Craigslist listing data (see t001_data_cleaning_impute), the original script trims
   price outliers, log-transforms price and odometer, then fits the two PROC REG collinearity/
   diagnostic models and the two PROC GLM ANOVAs exactly as written. Here project_new1 is seeded
   with a small already-imputed sample carrying the same columns instead of depending on the full
   pipeline, so the modeling steps run standalone. */

data project_new1;
  infile datalines dsd truncover;
  input price year manufacturer :$20. condition :$10. cylinders :$14.
        fuel :$10. odometer title_status :$10. transmission :$10.
        drive :$4. size :$12. type :$10.;
  datalines;
15500,2013,ford,good,6 cylinders,gas,98000,clean,automatic,4wd,full-size,truck
8995,2010,toyota,fair,4 cylinders,gas,142000,clean,automatic,fwd,mid-size,sedan
21999,2018,chevrolet,excellent,8 cylinders,gas,45000,clean,automatic,4wd,full-size,truck
12300,2012,nissan,good,6 cylinders,gas,88000,clean,automatic,fwd,mid-size,sedan
26500,2019,ram,excellent,8 cylinders,diesel,30000,clean,automatic,4wd,full-size,truck
9800,2011,jeep,good,6 cylinders,gas,105000,clean,manual,4wd,mid-size,SUV
17250,2016,subaru,good,6 cylinders,gas,72000,clean,automatic,4wd,mid-size,SUV
6200,2009,ford,fair,4 cylinders,gas,160000,clean,automatic,fwd,mid-size,sedan
31500,2020,gmc,excellent,8 cylinders,gas,15000,clean,automatic,4wd,full-size,truck
3200,2005,chevrolet,fair,4 cylinders,gas,190000,salvage,automatic,fwd,mid-size,sedan
14800,2014,honda,good,4 cylinders,gas,95000,clean,automatic,fwd,mid-size,sedan
19999,2017,toyota,excellent,6 cylinders,gas,50000,clean,automatic,4wd,mid-size,truck
7300,2016,ford,good,4 cylinders,gas,68000,clean,automatic,fwd,mid-size,sedan
8700,2008,dodge,fair,8 cylinders,gas,175000,rebuilt,automatic,4wd,full-size,truck
23800,2019,jeep,excellent,6 cylinders,gas,28000,clean,automatic,4wd,mid-size,SUV
5100,2007,honda,fair,4 cylinders,gas,150000,clean,manual,fwd,compact,sedan
16400,2015,ford,good,6 cylinders,gas,80000,clean,automatic,4wd,mid-size,SUV
28900,2020,toyota,excellent,6 cylinders,gas,20000,clean,automatic,4wd,mid-size,truck
11200,2013,mazda,good,4 cylinders,gas,90000,clean,automatic,fwd,mid-size,sedan
20500,2017,chevrolet,good,8 cylinders,gas,58000,clean,automatic,4wd,full-size,truck
;
run;

*remove price outlier and logprice;
proc univariate data=project_new1 noprint;
var price year;
output out=percentiles3 pctlpts=95 to 100 by 1 pctlpre=price_ year_
pctlname=P95 P96 P97 P98 P99 P100;
run;

 data project_new1;
set project_new1(where=(price between 3000 and 70000));
logprice = log(price);
run;

*univariate and boxplot year;
data project_new1;
set project_new1(where=(year between 2003 and 2021));
run;

*univariate odometer;
data project_new1;
set project_new1;
logodometer = log(odometer);
run;

*linear regressions price by odometer;
ods graphics on;

proc reg data=project_new1 ;
   wyear: model logprice= logodometer year / vif;
   title 'Collinearity Diagnostics';
	run;
	quit;

proc reg data=project_new1  PLOTS(MAXPOINTS=none);
continuous: model logprice= logodometer year;
title "logprice-logodometer & year Model - Generate Diagnostic Plots";
run;

***ANOVA;
*logprice by title_status;
proc glm data=project_new1 PLOTS(MAXPOINTS=none ) ;
	class title_status;
	model logprice = title_status /ss3;
	title "ANOVA by title_status";
	run;
	quit;

*logprice by condition;
proc glm data=project_new1 PLOTS(MAXPOINTS=none ) ;
	class condition;
	model logprice = condition /ss3;
	title "ANOVA by condition";
	run;
	quit;
