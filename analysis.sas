/* Portable version of the coursework analysis. Set this to your own CSV. */
%let csv_path=/path/to/data.csv;
proc import datafile="&csv_path" out=work.finance dbms=csv replace;
    guessingrows=max;
    getnames=yes;
run;

proc surveyselect data=work.finance out=work.sample
    method=srs samprate=0.15 seed=123;
run;

data work.budget;
    set work.sample;
    Total_Expenses = Rent + Loan_Repayment + Insurance + Groceries +
        Transport + Eating_Out + Entertainment + Utilities + Healthcare +
        Education + Miscellaneous;
    Estimated_Savings = Income - Total_Expenses;
    array monetary {*} Income Total_Expenses Estimated_Savings
        Desired_Savings Desired_Savings_Percentage;
    do i=1 to dim(monetary);
        monetary{i} = round(monetary{i},0.01);
    end;
    drop i;
run;

proc means data=work.budget n nmiss mean std min max;
    var Income Total_Expenses Estimated_Savings;
run;

proc sgplot data=work.budget;
    histogram Estimated_Savings;
    density Estimated_Savings / type=kernel;
run;

proc sgplot data=work.budget;
    reg x=Total_Expenses y=Estimated_Savings;
run;

/* Team comparisons, reconstructed from the reported analyses. */
proc corr data=work.budget;
    var Total_Expenses Desired_Savings Desired_Savings_Percentage;
    with Estimated_Savings;
run;

proc glm data=work.budget;
    class City_Tier;
    model Estimated_Savings=City_Tier;
run;
quit;

proc glm data=work.budget;
    class Occupation;
    model Estimated_Savings=Occupation;
run;
quit;

proc reg data=work.budget;
    model Estimated_Savings=Desired_Savings Desired_Savings_Percentage;
run;
quit;
