* Teaching draft; not execution-tested. Verify paths, survey documentation and dependencies.
/*****************************************************************************
* STATA TRAINING - VVGNLI
* Module 0: Introduction and Setup
* Author: Dr Abdulla
* Date: June 2026
* Purpose: Familiarize with Stata interface, environment setup, & best practices
*****************************************************************************/

/* Always start your do-file with a header describing its purpose */

// Clear the workspace to start fresh (drops data, matrices, and scalars)
clear all

// Close any open graph windows to prevent desktop clutter
graph drop _all

// Set more off to ensure continuous execution without prompting for page breaks
set more off

// Check and freeze your Stata version for execution reproducibility
version 19

// Display current working directory
pwd

// Change working directory (modify path as needed to your local environment)
// cd "C:/Users/YourName/Documents/StataTraining"

// Create a log file to record your session commands and output terminal text
// log using "session1.log", text replace

// Display system parameters and internal return values
creturn list

// Check available system directories and installation paths
sysdir

/* Note: We'll use sysuse to load Stata's built-in datasets.
   These are stored in the PLUS and BASE directories inside your installation */

// List available system datasets
display "System datasets we'll use today:"
display "- auto.dta (automobile data)"
display "- census.dta (US census data)"
display "- lifeexp.dta (life expectancy data)"
display "- nlsw88.dta (National Longitudinal Survey)"
display "- bplong.dta & bpwide.dta (blood pressure panel data)"

/* Best Practices for Do-Files:
   1. Always include a header with metadata (Author, Date, Version, Purpose)
   2. Comment your code liberally to ensure work is auditable
   3. Use clear visual section breaks
   4. Keep your code legible with consistent indentation and case rules
   5. Test your code block-by-block using local execution chunks
*/

display "Setup complete! Ready to begin training."


/*****************************************************************************
* Module 1: Loading and Exploring Data
* Dataset: auto.dta (1978 Automobile Data)
* Purpose: Learn fundamental data exploration and inspection commands
*****************************************************************************/

*------------------------------------------------------------------------------*
* 1.1: Loading Data
*------------------------------------------------------------------------------*

// Load the auto dataset (built-in Stata dataset)
sysuse auto.dta, clear

/* The 'clear' option removes any data currently in memory to make room.
   auto.dta contains information on 74 automobiles from 1978 */

// Display a confirmation message
display "Dataset loaded successfully!"

*------------------------------------------------------------------------------*
* 1.2: Understanding Data Structure
*------------------------------------------------------------------------------*

// Describe the dataset - structurally evaluates variables, storage types, labels
describe

/* Key information from describe:
   - Number of observations (N, rows)
   - Number of variables (k, columns)
   - Variable names, storage types (byte, int, float, double, string)
   - Storage format and mapped value labels
*/

// Get a compact structural summary
describe, short

// List variable names only (useful for copy-pasting variable arrays)
describe, simple

// Count the number of observations explicitly in memory
count

// Display the first 10 observations across all variables
list in 1/10

// Display first 10 observations of specific variables of analytical interest
list make price mpg in 1/10

// Browse the data in Data Editor (view-only mode protects raw data)
// browse in 1/20

/* Note: browse opens the Data Editor window in read-only mode.
   Use 'edit' only when executing intentional manual modifications */

*------------------------------------------------------------------------------*
* 1.3: Understanding Variables
*------------------------------------------------------------------------------*

// Display structural attributes and text labels for specific variables
describe make price mpg weight foreign

// Show a compact view of how a variable is stored and filled
codebook make, compact

// Detailed codebook documentation for a continuous numeric variable
codebook price

// For categorical variables, evaluate unique numeric mappings and value labels
codebook foreign

// List unique values and absolute frequencies of a categorical variable
tabulate foreign

// Inspect technical distribution properties and binary patterns
inspect foreign

*------------------------------------------------------------------------------*
* 1.4: Data Types and Formats
*------------------------------------------------------------------------------*

// Summarize center, spread, and range for continuous numeric variables
summarize price mpg weight

// Inspect properties of a string variable
describe make

// Inspect value label dictionaries mapped to numeric indicators
labelbook origin

// Display explicit value label mappings assigned to raw numbers
label list origin

*------------------------------------------------------------------------------*
* 1.5: Quick Data Checks
*------------------------------------------------------------------------------*

// Check for missing values systematically across all variables
misstable summarize

// Count missing values for specific variables explicitly
count if missing(price)
count if missing(rep78)

// Display explicit observations containing missing fields
list make rep78 if missing(rep78)

// Dynamically list variables matching specific storage groups
ds, has(type numeric)
ds, has(type string)

*------------------------------------------------------------------------------*
* 1.6: Basic Variable Inspection
*------------------------------------------------------------------------------*

// Look at the absolute and relative frequency distribution of a variable
tab foreign

// Inspect frequencies including missing records explicitly
tab foreign, missing

// Two-way contingency table (Cross-tabulation)
tab foreign rep78

// Summary statistics for continuous variables (Sample Moments)
summarize price mpg weight length

// Extended detailed descriptive summary statistics
summarize price mpg, detail

/* The detail option provides:
   - Percentiles (p1, p5, p10, p25, p50 [median], p75, p90, p95, p99)
   - Extreme values (Four lowest and four highest observations)
   - Higher-order sample moments: Variance, Skewness, Kurtosis
*/

*------------------------------------------------------------------------------*
* 1.7: Sorting and Ordering
*------------------------------------------------------------------------------*

// Sort data by price in ascending order
sort price
list make price in 1/5

// Sort data in descending order using the generalized sort command
gsort -price
list make price in 1/5

// Sort hierarchically across multiple nested variables
sort foreign price
list make foreign price in 1/10

*------------------------------------------------------------------------------*
* 1.8: Basic Filtering and Subsetting
*------------------------------------------------------------------------------*

// Count subset records based on boolean logical states
count if foreign == 1
count if foreign == 0

// Filter and list attributes based on inequality conditions
list make price if price > 10000

// Filter using joint intersection conditions (AND logic)
list make mpg price if mpg > 25 & foreign == 1

// Combine conditions with intersection (&) and union (|) logical gates
count if price > 10000 & mpg > 20
count if price > 10000 | mpg > 30

*------------------------------------------------------------------------------*
* 1.9: Getting Help
*------------------------------------------------------------------------------*

// Access internal Stata documentation for syntax rules
help describe
help summarize
help list

// Search across local indexes and web repositories for relevant packages
// search regression
// findit panel data

display "Module 1 Complete: Data exploration fundamentals mastered!"


/*****************************************************************************
* Module 2: Descriptive Statistics
* Dataset: auto.dta
* Purpose: Master descriptive statistical workflows and sample statistics
*****************************************************************************/

// Load data
sysuse auto.dta, clear

*------------------------------------------------------------------------------*
* 2.1: Basic Summary Statistics
*------------------------------------------------------------------------------*

// Summary table for all variables in the dataset
summarize

// Target specific columns for point statistics
summarize price mpg weight

// Unpack full distribution moments and shapes
summarize price mpg weight, detail

// Construct customized table of descriptive statistics using tabstat
tabstat price mpg weight, statistics(mean sd min max n) columns(statistics)

// Append specific distribution parameters and percentiles using continuation tags
tabstat price mpg weight, statistics(mean sd min max p25 p50 p75 n) ///
    columns(statistics)

/* The '///' sequence allows line breaks inside long command arguments */

*------------------------------------------------------------------------------*
* 2.2: Statistics by Groups
*------------------------------------------------------------------------------*

// Sort and execute summary tables across discrete sub-populations
bysort foreign: summarize price mpg weight

// Alternative syntax utilizing the inline 'sort' conditional argument
by foreign, sort: summarize price

// Construct structured publication tables grouped by specific variables
tabstat price mpg weight, by(foreign) statistics(mean sd min max n)

// Conduct an independent two-sample t-test comparing group sample means
ttest price, by(foreign)

/* ttest output exposes:
   - Sample parameters across both distinct sub-samples
   - Point estimate of the difference between group means
   - Standard error of the difference and calculated test statistics
*/

*------------------------------------------------------------------------------*
* 2.3: Frequency Tables
*------------------------------------------------------------------------------*

// One-way relative frequency tracking
tabulate foreign

// Expose internal missing counts inside structural distributions
tabulate foreign, missing

// Inspect cell distributions of multi-valued ordered categorical items
tab rep78

// Treat missing states as valid structural cells inside tabulations
tab rep78, missing

*------------------------------------------------------------------------------*
* 2.4: Cross-Tabulations (Two-Way Tables)
*------------------------------------------------------------------------------*

// Build raw two-way conditional matrices
tabulate foreign rep78

// Condition on rows (Row percentages sum up to 100%)
tabulate foreign rep78, row

// Condition on columns (Column percentages sum up to 100%)
tabulate foreign rep78, col

// Extract global cell proportions
tabulate foreign rep78, cell

// Output comprehensive matrix detailing all frequency types simultaneously
tabulate foreign rep78, row col cell

// Conduct Pearson's Chi-Square Test for Independence
tabulate foreign rep78, chi2

/* Chi-Square Test of Independence:
   - Null Hypothesis (H0): Group criteria are independent
   - Alternative Hypothesis (H1): Group criteria are statistically associated
*/

// Report expected cell frequencies under the null hypothesis
tabulate foreign rep78, expected

*------------------------------------------------------------------------------*
* 2.5: Creating Summary Tables
*------------------------------------------------------------------------------*

// Construct analytical summaries over a grouping attribute
table foreign, contents(mean price mean mpg mean weight n)

// Generate a two-dimensional cross-tabulated table of means
table foreign rep78, contents(mean price n)

// Structure professional outputs with custom numeric rounding masks
tabstat price mpg weight length, by(foreign) ///
    statistics(mean sd) format(%9.2f)

*------------------------------------------------------------------------------*
* 2.6: Correlations
*------------------------------------------------------------------------------*

// Generate sample Pearson correlation coefficient matrix
correlate price mpg weight length

// Generate pairwise correlations displaying exact p-values for linear association
pwcorr price mpg weight length, sig

// Display sample bounds alongside significance tests
pwcorr price mpg weight length, sig obs

/* Correlation Interpretation Matrix:
   - Values trace bound boundaries within [-1, +1]
   - sign denotes direction; absolute value indicates linear strength
*/

// Fast dual-variable association check
correlate price mpg

*------------------------------------------------------------------------------*
* 2.7: Percentiles and Quantiles
*------------------------------------------------------------------------------*

// Inspect standard quantiles directly from extended summaries
summarize price, detail

// Extrapolate exact custom percentile cutoffs
centile price, centile(10 25 50 75 90 95 99)

// Partition the continuous range into discrete ordinal quartiles
xtile price_quartile = price, nquantiles(4)
tab price_quartile

// Partition data into 10 symmetric decile bins
xtile price_decile = price, nquantiles(10)
tab price_decile

*------------------------------------------------------------------------------*
* 2.8: Measures of Spread
*------------------------------------------------------------------------------*

// Isolate and display sample standard variance metrics
summarize price
display "Standard deviation: " r(sd)
display "Variance: " r(Var)

// Compute the Coefficient of Variation (CV = SD / Mean)
summarize price
display "Coefficient of variation: " r(sd)/r(mean)

// Unveil absolute range boundary spreads
summarize price, detail
display "Range: " r(max) - r(min)

// Calculate the robust Interquartile Range (IQR = p75 - p25)
summarize price, detail
display "IQR: " r(p75) - r(p25)

*------------------------------------------------------------------------------*
* 2.9: Working with Stored Results
*------------------------------------------------------------------------------*

// Execute a standard calculation command to populate internal background scalars
summarize price

// Inspect available internal return scalars stored in background memory
return list

// Fetch dynamic background values into custom mathematical displays
display "Mean price: $" r(mean)
display "Number of observations: " r(N)
display "Standard deviation: $" r(sd)

// Assign system return memory to custom, static user-defined scalars
summarize price
scalar mean_price = r(mean)
scalar sd_price = r(sd)

display "Mean: " mean_price
display "SD: " sd_price

*------------------------------------------------------------------------------*
* 2.10: Tabulating Multiple Variables
*------------------------------------------------------------------------------*

// Produce extensive composite reports across mixed structural features
tabstat price mpg weight rep78 headroom trunk, ///
    statistics(mean sd min max) ///
    columns(statistics) format(%9.2f)

// Group composite metrics across binary criteria splits
tabstat price mpg weight, by(foreign) ///
    statistics(mean median sd min max n) ///
    columns(statistics) format(%9.2f)

// Cross-tabulate secondary data markers over multiple conditions
table foreign rep78, contents(mean price sd price n)

display "Module 2 Complete: Descriptive statistics mastered!"


/*****************************************************************************
* Module 3: Data Visualization - Part 1 (Basic Graphs)
* Dataset: auto.dta, lifeexp.dta
* Purpose: Structural and distributive graphing workflows
*****************************************************************************/

sysuse auto.dta, clear

*------------------------------------------------------------------------------*
* 3.1: Histograms (Distribution of Continuous Variables)
*------------------------------------------------------------------------------*

// Render a base density histogram
histogram price

// Alter visual granularity by modifying explicit cell bin counts
histogram price, bin(20)

// Superimpose a theoretical parametric normal density curve
histogram price, normal

// Apply aesthetic contextual annotation parameters
histogram price, bin(15) ///
    title("Distribution of Car Prices") ///
    xtitle("Price (USD)") ///
    ytitle("Density") ///
    note("Source: 1978 Automobile Data")

// Swap density metrics to absolute scale frequencies
histogram price, frequency bin(15) ///
    title("Car Price Distribution")

// Generate isolated comparative charts partitioned by group traits
histogram price, by(foreign) ///
    title("Price Distribution by Origin")

*------------------------------------------------------------------------------*
* 3.2: Box Plots (Distribution Summary)
*------------------------------------------------------------------------------*

// Generate a univariate box-and-whisker visualization
graph box price

/* Box plot metrics explained:
   - Core Box: Outlines the Interquartile Range (25th to 75th percentiles)
   - Median Line: Represents the 50th percentile marker
   - Whiskers: Extend to boundaries within 1.5 * IQR from box edges
   - Independent Points: Identify outliers beyond whisker limits
*/

// Compare structural box ranges grouped across categories
graph box price, over(foreign)

// Rotate visual orientation to horizontal axis configurations
graph hbox price, over(foreign)

// Compare distributions of distinct variables side-by-side
graph box price mpg weight

// Apply titles and descriptive axes labels
graph box price, over(foreign) ///
    title("Price Distribution by Car Origin") ///
    ytitle("Price (USD)") ///
    note("Box shows IQR, line shows median")

*------------------------------------------------------------------------------*
* 3.3: Bar Charts (Categorical Variables)
*------------------------------------------------------------------------------*

// Display an aggregated mean value across ordinal category bins
graph bar (mean) price, over(rep78)

// Format labels and embed actual values directly above bars
graph bar (mean) price, over(rep78) ///
    title("Average Price by Repair Record") ///
    ytitle("Mean Price (USD)") ///
    blabel(total, format(%9.0f))

// Contrast multiple structural aggregates across group features
graph bar (mean) price (median) price, over(rep78) ///
    legend(label(1 "Mean") label(2 "Median"))

// Generate nested combinations of multiple categorical tiers
graph bar (mean) price, over(rep78) over(foreign) ///
    title("Mean Price by Repair Record and Origin")

// Re-orient bar layout to horizontal axes settings
graph hbar (mean) price, over(rep78)

*------------------------------------------------------------------------------*
* 3.4: Scatter Plots (Relationship Between Variables)
*------------------------------------------------------------------------------*

// Map two continuous numeric scales to a basic Cartesian scatter plot
scatter mpg weight

// Polish axes definitions and titles
scatter mpg weight, ///
    title("Fuel Efficiency vs. Vehicle Weight") ///
    xtitle("Weight (lbs)") ///
    ytitle("Miles per Gallon")

// Superimpose a linear predictive OLS trend line over the scatter data
scatter mpg weight || lfit mpg weight

/* The '||' operator nests graph layers on a shared canvas */

// Superimpose a non-linear quadratic trend line over the scatter data
scatter mpg weight || qfit mpg weight

// Format layer themes and legend markers
scatter mpg weight || lfit mpg weight, ///
    title("MPG vs Weight") ///
    legend(label(1 "Observed") label(2 "Linear Fit"))

// Partition scatter diagrams into distinct group matrices
scatter mpg weight, by(foreign)

// Group scatter points using distinct color codes
scatter mpg weight, mcolor(foreign)

// Explicitly plot customized layers with distinct symbols and keys
twoway (scatter mpg weight if foreign==0, msymbol(circle) mcolor(blue)) ///
       (scatter mpg weight if foreign==1, msymbol(triangle) mcolor(red)), ///
       legend(label(1 "Domestic") label(2 "Foreign")) ///
       title("MPG vs Weight by Origin")

*------------------------------------------------------------------------------*
* 3.5: Line Graphs (Trends Over Time/Ordered Variable)
*------------------------------------------------------------------------------*

// Load actual U.S. historical longitudinal life expectancy data
sysuse uslifeexp.dta, clear

// Line graph: Plots average U.S. life expectancy across years
line le year, ///
    title("U.S. Life Expectancy Trend") ///
    xtitle("Year") ytitle("Life Expectancy (Years)")

// Superimpose multiple trend sequences on a single canvas
twoway (line le year, lcolor(black) lwidth(medium)) ///
       (line le_w year, lcolor(blue) lpattern(dash)) ///
       (line le_b year, lcolor(red) lpattern(shortdash)), ///
       title("U.S. Life Expectancy Trends by Demographic") ///
       xlabel(1900(20)2000) ///
       legend(order(1 "Total" 2 "White" 3 "Black") position(6) cols(3)) ///
       graphregion(color(white)) plotregion(color(white))

/* CRITICAL STEP FOR STUDENTS: Reload auto.dta immediately after this chart 
   so the downstream Section 3.6 can find 'price' and 'mpg' without breaking */
sysuse auto.dta, clear

*------------------------------------------------------------------------------*
* 3.6: Combining Graphs
*------------------------------------------------------------------------------*

sysuse auto, clear

// Cache multiple graphs in memory using distinct names
histogram price, name(g1, replace) title("Price Distribution")
histogram mpg, name(g2, replace) title("MPG Distribution")
scatter mpg price, name(g3, replace) title("MPG vs Price")
graph box price, over(foreign) name(g4, replace) title("Price by Origin")

// Splice the cached visualizations into a unified panel grid
graph combine g1 g2 g3 g4, ///
    title("Auto Data Summary Visualizations") ///
    note("Source: 1978 Automobile Data")

*------------------------------------------------------------------------------*
* 3.7: Saving Graphs
*------------------------------------------------------------------------------*

// Generate target plot
scatter mpg weight, title("MPG vs Weight")

// Export as an internal editable Stata format (.gph)
graph save "mpg_weight.gph", replace

// Export as standard image for presentations and reports (.png)
graph export "mpg_weight.png", replace width(800)

// Export as vector graphics for professional typesetting (.pdf)
graph export "mpg_weight.pdf", replace

// Export as Encapsulated PostScript for LaTeX manuscripts (.eps)
graph export "mpg_weight.eps", replace

*------------------------------------------------------------------------------*
* 3.8: Graph Schemes (Overall Appearance)
*------------------------------------------------------------------------------*

// Identify active graphical layout schema parameters
query graphics

// Cycle across baseline visualization palettes
scatter mpg weight, scheme(s1color)
graph export "graph_s1color.png", replace

scatter mpg weight, scheme(s2color)
graph export "graph_s2color.png", replace

// Apply a professional layout style matching news outlet themes
scatter mpg weight, scheme(economist)
graph export "graph_economist.png", replace

// Standardize the preferred layout theme for the duration of the Stata session
set scheme s1color

display "Module 3 Part 1 Complete: Basic visualization mastered!"


/*****************************************************************************
* Module 4: Data Visualization - Part 2 (Advanced Customization)
* Datasets: auto.dta, lifeexp.dta
* Purpose: Publication-grade visualization formatting
*****************************************************************************/

sysuse auto.dta, clear

*------------------------------------------------------------------------------*
* 4.1: Advanced Scatter Plots with Customization
*------------------------------------------------------------------------------*

// Refine scatter plots using marker formatting, transparency, and padding options
scatter mpg weight, ///
    mcolor(navy) msize(medium) msymbol(diamond) ///
    title("Fuel Efficiency vs Vehicle Weight", size(large) color(black)) ///
    subtitle("1978 Automobile Data", size(medium)) ///
    xtitle("Weight (pounds)", size(medium)) ///
    ytitle("Miles per Gallon", size(medium)) ///
    note("Source: Auto dataset", size(small)) ///
    graphregion(color(white)) plotregion(color(white))

/* Advanced layout options:
    - mcolor: Modifies color palette and sets transparency rules
    - msymbol: Directs geometric marker structural forms
    - graphregion / plotregion: Strips background tint fills to crisp white
*/

// Assign contrasting marker geometries to group data splits
scatter mpg weight, ///
    mcolor(foreign) msize(medium) ///
    msymbol(circle) ///
    title("MPG vs Weight by Origin") ///
    legend(label(1 "Domestic") label(2 "Foreign") position(6))

*------------------------------------------------------------------------------*
* 4.2: Fitted Lines with Confidence Intervals
*------------------------------------------------------------------------------*

// Superimpose an OLS fit line bundled with standard 95% confidence interval bands
twoway (scatter mpg weight, mcolor(navy%50) msize(small)) ///
       (lfit mpg weight, lcolor(red) lwidth(thick)) ///
       (lfitci mpg weight, fcolor(red%20) lcolor(red%30)), ///
       title("MPG vs Weight with 95% CI") ///
       legend(order(1 "Observed" 2 "Fitted" 3 "95% CI"))

/* Note: %50 and %20 assign explicit alpha opacity transparency codes */

// Render independent regression slopes across different groups on a single axis
twoway (scatter mpg weight if foreign==0, mcolor(blue)) ///
       (scatter mpg weight if foreign==1, mcolor(red)) ///
       (lfit mpg weight if foreign==0, lcolor(blue)) ///
       (lfit mpg weight if foreign==1, lcolor(red)), ///
       title("MPG vs Weight by Origin") ///
       legend(order(1 "Domestic" 2 "Foreign" 3 "Fit: Domestic" 4 "Fit: Foreign"))

*------------------------------------------------------------------------------*
* 4.3: Adding Reference Lines and Labels
*------------------------------------------------------------------------------*

// Embed analytical horizontal and vertical intercept guidelines
scatter mpg price, ///
    yline(20, lcolor(red) lpattern(dash)) ///
    xline(6000, lcolor(blue) lpattern(dash)) ///
    title("MPG vs Price") ///
    note("Dashed lines show median values")

// Label regional sectors within coordinates
scatter mpg weight, ///
    text(40 2000 "High Efficiency", size(small)) ///
    text(15 4500 "Low Efficiency", size(small)) ///
    title("Fuel Efficiency Categories")

// Explicitly anchor observation string names to scatter points
scatter mpg weight, mlabel(make) mlabsize(tiny) ///
    title("Cars Labeled by Make")

// Isolate and append labels exclusively to outlier points
scatter mpg weight, ///
    mlabel(make) if mpg > 35 | weight > 4500 ///
    mlabsize(vsmall) mlabposition(12) ///
    title("Outlier Cars Labeled")

*------------------------------------------------------------------------------*
* 4.4: Advanced Two-Way Plots
*------------------------------------------------------------------------------*

// Generate a sorted connected line plot
sort price
twoway connected mpg price, ///
    msymbol(circle) mcolor(navy) ///
    lcolor(navy) lpattern(solid) ///
    title("MPG by Price (Connected)")

// Generate a shaded area distribution trend plot
sysuse lifeexp, clear
keep if country == "United States"

twoway area lexp year, ///
    color(blue%30) ///
    title("US Life Expectancy Over Time") ///
    ytitle("Life Expectancy (years)") ///
    xtitle("Year")

// Complex layered longitudinal tracking with multi-parameter axis scaling
sysuse lifeexp, clear
keep if inlist(country, "United States", "United Kingdom", "Germany")

twoway (line lexp year if country=="United States", lcolor(blue) lwidth(thick)) ///
       (line lexp year if country=="United Kingdom", lcolor(red) lwidth(thick)) ///
       (line lexp year if country=="Germany", lcolor(green) lwidth(thick)), ///
       title("Life Expectancy Trends", size(large)) ///
       subtitle("Selected Countries, 1900-2000") ///
       xtitle("Year") ytitle("Life Expectancy (years)") ///
       legend(order(1 "USA" 2 "UK" 3 "Germany") position(11) ring(0)) ///
       xlabel(1900(20)2000, grid) ///
       ylabel(20(10)80, angle(0) grid) ///
       graphregion(color(white)) plotregion(color(white))

/* Axis options explained:
    - position(11) ring(0): Places the legend box directly inside the plot field
    - angle(0): Flips y-axis text to read horizontally
*/

*------------------------------------------------------------------------------*
* 4.5: Dual Axis Plots
*------------------------------------------------------------------------------*

sysuse auto, clear

// Collapse continuous fields down to mean aggregates across categories
collapse (mean) mean_price=price (mean) mean_mpg=mpg, by(rep78)

// Construct dual-axis diagrams overlaying disparate measurement metrics
twoway (bar mean_price rep78, yaxis(1)) ///
       (line mean_mpg rep78, yaxis(2) lwidth(thick) lcolor(red)), ///
       ytitle("Mean Price (USD)", axis(1)) ///
       ytitle("Mean MPG", axis(2)) ///
       xtitle("Repair Record") ///
       legend(order(1 "Price" 2 "MPG")) ///
       title("Price and MPG by Repair Record")

*------------------------------------------------------------------------------*
* 4.6: Matrix Plots (Scatterplot Matrix)
*------------------------------------------------------------------------------*

sysuse auto, clear

// Construct a pairwise multivariate scatter matrix
graph matrix price mpg weight length, ///
    half ///
    title("Scatterplot Matrix") ///
    msymbol(circle) msize(small) mcolor(navy%50)

/* Note: 'half' drops redundant mirror duplicates above the main diagonal */

*------------------------------------------------------------------------------*
* 4.7: Categorical Variable Plots
*------------------------------------------------------------------------------*

// Render horizontal dot summary charts (preferred over busy bar graphs)
graph dot (mean) price (mean) mpg, over(rep78) ///
    title("Mean Price and MPG by Repair Record") ///
    legend(label(1 "Price") label(2 "MPG"))

// Unpack multi-tiered layered nested categorical matrices
graph dot (mean) price, over(foreign) over(rep78) ///
    marker(1, msymbol(circle) msize(medium)) ///
    title("Mean Price by Repair Record and Origin")

*------------------------------------------------------------------------------*
* 4.8: Pie Charts
*------------------------------------------------------------------------------*

// Isolate binary indicators and extract structural percentage maps
tab foreign, gen(origin_)
egen total = total(origin_1)
gen pct_domestic = origin_1/total * 100
gen pct_foreign = origin_2/total * 100

// Map basic pie chart proportions
graph pie, over(foreign) ///
    plabel(_all percent, format(%4.1f) size(medium)) ///
    title("Distribution by Origin") ///
    legend(label(1 "Domestic") label(2 "Foreign"))

*------------------------------------------------------------------------------*
* 4.9: Custom Color Schemes
*------------------------------------------------------------------------------*

sysuse auto, clear

// Input custom corporate or academic RGB codes directly into color options
scatter mpg weight, ///
    mcolor("51 102 204") ///
    title("Custom Color Scatter") ///
    graphregion(color(white))

// Map custom discrete hexadecimal colors manually across subset features
twoway (scatter mpg weight if foreign==0, mcolor("228 26 28")) ///
       (scatter mpg weight if foreign==1, mcolor("55 126 184")), ///
       legend(label(1 "Domestic") label(2 "Foreign")) ///
       title("Color-Coded Scatter")

*------------------------------------------------------------------------------*
* 4.10: Publication-Ready Figure
*------------------------------------------------------------------------------*

sysuse auto, clear

// Discretize continuous weight tracking into strict ordinal factor definitions
gen size_cat = 1 if weight < 3000
replace size_cat = 2 if weight >= 3000 & weight < 4000
replace size_cat = 3 if weight >= 4000 & !missing(weight)
label define size_lbl 1 "Small" 2 "Medium" 3 "Large"
label values size_cat size_lbl

// Generate a publication-quality visualization with crisp layouts and clear keys
twoway (scatter mpg price if size_cat==1, msymbol(circle) mcolor(green) msize(medium)) ///
       (scatter mpg price if size_cat==2, msymbol(square) mcolor(blue) msize(medium)) ///
       (scatter mpg price if size_cat==3, msymbol(triangle) mcolor(red) msize(medium)) ///
       (lfit mpg price, lcolor(black) lwidth(medthick)), ///
       title("Fuel Efficiency vs. Price by Vehicle Size", size(large) color(black)) ///
       subtitle("1978 Automobile Data", size(medium)) ///
       xtitle("Price (USD)", size(medium)) ///
       ytitle("Fuel Efficiency (MPG)", size(medium)) ///
       xlabel(, grid format(%6.0fc)) ///
       ylabel(10(5)45, grid angle(0)) ///
       legend(order(1 "Small (<3000 lbs)" 2 "Medium (3000-4000 lbs)" ///
                    3 "Large (>4000 lbs)" 4 "Overall Trend") ///
              position(6) cols(2) size(small)) ///
       note("Source: Auto dataset. Linear fit across all vehicle sizes.", size(vsmall)) ///
       graphregion(color(white)) plotregion(color(white)) ///
       scheme(s1color)

// Output the high-resolution vector and raster assets
graph export "publication_figure.png", replace width(1200)
graph export "publication_figure.pdf", replace

display "Module 4 Complete: Advanced visualization mastered!"


/*****************************************************************************
* Module 5: Data Management - Part 1 (Creating and Modifying Variables)
* Dataset: auto.dta
* Purpose: Variable transformations, transformations, and indexing arithmetic
*****************************************************************************/

sysuse auto.dta, clear

*------------------------------------------------------------------------------*
* 5.1: Creating New Variables with GENERATE
*------------------------------------------------------------------------------*

// Apply linear arithmetic transformations
generate price_1000 = price / 1000
label variable price_1000 "Price in thousands of USD"

list make price price_1000 in 1/10

// Execute non-linear logarithmic and mathematical transformations
generate log_price = log(price)
generate sqrt_weight = sqrt(weight)
generate price_squared = price^2

// Logarithmic forms are heavily leveraged to track percentage elasticities
describe log_price

*------------------------------------------------------------------------------*
* 5.2: Modifying Existing Variables with REPLACE
*------------------------------------------------------------------------------*

// Initialize a copy to safely experiment on before modifying values
generate price_modified = price

// Re-scale subsets conditionally using targeted criteria logical blocks
replace price_modified = price_modified * 1.1 if foreign == 1
list make price price_modified foreign in 1/10

// Map a continuous range into discrete ordinal group codes conditionally
generate price_category = .
replace price_category = 1 if price < 5000
replace price_category = 2 if price >= 5000 & price < 10000
replace price_category = 3 if price >= 10000 & !missing(price)

// Verify structural mapping alignment using conditional summaries
tab price_category, missing
summarize price if price_category == 1
summarize price if price_category == 2
summarize price if price_category == 3

*------------------------------------------------------------------------------*
* 5.3: Working with Strings
*------------------------------------------------------------------------------*

// Isolate string properties for modification
generate make_copy = make
describe make_copy

// Isolate text substrings using automated spacing markers
generate manufacturer = word(make, 1)
list make manufacturer in 1/10

// Count baseline character storage arrays inside text cells
generate make_length = length(make)

// Standardize text attributes into capitalized profiles
generate make_upper = upper(make)

// Standardize text attributes into lowercase profiles
generate make_lower = lower(make)

*------------------------------------------------------------------------------*
* 5.4: Creating Categorical Variables
*------------------------------------------------------------------------------*

// Method 1: Iterative configuration using generate and replace parameters
generate weight_cat = .
replace weight_cat = 1 if weight < 3000
replace weight_cat = 2 if weight >= 3000 & weight < 4000
replace weight_cat = 3 if weight >= 4000 & !missing(weight)

// Build a dictionary mapping numeric indicators to descriptive string labels
label define weight_lbl 1 "Light" 2 "Medium" 3 "Heavy"
label values weight_cat weight_lbl
label variable weight_cat "Vehicle weight category"

// Inspect raw structural values alongside their text descriptions
tab weight_cat
tab weight_cat, nolabel

// Method 2: Execute immediate bracket recoding transformations
recode weight (min/2999=1 "Light") (3000/3999=2 "Medium") ///
              (4000/max=3 "Heavy"), gen(weight_cat2)

tab weight_cat2

// Method 3: Automatically slice variables into symmetric percentile chunks
egen weight_quartile = cut(weight), group(4)
tab weight_quartile

*------------------------------------------------------------------------------*
* 5.5: Creating Dummy (Binary) Variables
*------------------------------------------------------------------------------*

// Initialize structural indicators using logical thresholds
generate is_expensive = 0
replace is_expensive = 1 if price > 8000

// Initialize boolean variables instantly using comparative evaluations
generate is_efficient = (mpg > 25)

// Expand multi-valued attributes into independent binary indicator matrices
tab rep78, gen(rep_dummy_)
describe rep_dummy_*

// Isolate and map a clean binary mask configuration
generate is_foreign = (foreign == 1)

*------------------------------------------------------------------------------*
* 5.6: Using EGEN (Extended Generate)
*------------------------------------------------------------------------------*

// Compute static sample global expectations across all observations
egen mean_price = mean(price)

// Compute conditional sub-population expectations grouped by category
egen mean_price_by_foreign = mean(price), by(foreign)

// Compute sample variances across records
egen sd_price = sd(price)

// Compute cumulative summary accumulations
egen total_price = total(price)

// Compute localized row averages horizontally across related measurements
egen avg_dimensions = rowmean(length width headroom)

// Transform continuous data variations into standardized Z-score variables
egen price_std = std(price)
summarize price price_std

/* Note: Z-score metrics normalize variances down to exactly 0 mean and 1 SD */

// Enumerate filled observations distributed across categorical codes
egen count_by_foreign = count(price), by(foreign)

// Map ordinal rank positions sorted by field parameters
egen price_rank = rank(price)

*------------------------------------------------------------------------------*
* 5.7: Using BY Prefix with EGEN
*------------------------------------------------------------------------------*

// Track relative structural positions nested inside explicit group classifications
sort foreign price
by foreign: egen price_rank_within = rank(price)

// Enumerate current structural record row indexes within specific groups
by foreign: gen seq = _n

/* Technical definitions:
   - _n: Tracks active observation row index within current sub-sample
   - _N: Houses global count boundary of records belonging to that sub-sample
*/

// Enumerate maximum structural sub-population limits inside specific groups
by foreign: gen total_in_group = _N

*------------------------------------------------------------------------------*
* 5.8: Missing Value Management
*------------------------------------------------------------------------------*

// Run diagnostics on missing observation gaps
misstable summarize

// Flag missing data explicitly with a binary indicator variable
generate rep78_missing = missing(rep78)

// Impute missing spaces with the historical conditional median mark
generate rep78_filled = rep78
replace rep78_filled = 3 if missing(rep78)

// Execute mean-imputation workflows and track them with clear flags
generate rep78_imputed = rep78
generate rep78_imputed_flag = 0
summarize rep78
replace rep78_imputed = r(mean) if missing(rep78)
replace rep78_imputed_flag = 1 if missing(rep78)

*------------------------------------------------------------------------------*
* 5.9: Logical Operators and Complex Conditions
*------------------------------------------------------------------------------*

// Filter using conditional joint intersections (&)
generate expensive_efficient = (price > 8000 & mpg > 25)

// Filter using conditional alternative unions (|)
generate extreme = (price > 12000 | mpg > 35)

// Flip structural logical boolean states (!)
generate not_foreign = !foreign

// Evaluate structural cluster matching using string sets
generate american_brand = inlist(manufacturer, "AMC", "Buick", "Cad.", ///
    "Chev.", "Dodge", "Ford", "Linc.", "Merc.", "Olds", "Plym.", "Pont.")

// Verify boundary tracking spans using numerical ranges
generate mid_price = inrange(price, 5000, 10000)

*------------------------------------------------------------------------------*
* 5.10: Date Variables (Using Different Dataset)
*------------------------------------------------------------------------------*

// Build explicit sample arrays to practice working with dates
clear
set obs 100
generate date_string = "2023-01-01"
replace date_string = "2023-02-15" if _n > 50

// Translate string values into numeric epoch calendar integers
generate date_numeric = date(date_string, "YMD")
format date_numeric %td

// Isolate calendar day, month, and year parts from numeric date integers
generate year = year(date_numeric)
generate month = month(date_numeric)
generate day = day(date_numeric)

// Map numeric indexes to standard days of the week
generate dow = dow(date_numeric)
label define dow_lbl 0 "Sun" 1 "Mon" 2 "Tue" 3 "Wed" 4 "Thu" 5 "Fri" 6 "Sat"
label values dow dow_lbl

tab dow

display "Module 5 Part 1 Complete: Variable creation mastered!"


/*****************************************************************************
* Module 6: Data Management - Part 2 (Reshaping and Merging)
* Datasets: bpwide.dta, bplong.dta, auto.dta
* Purpose: Mastering reshape structural forms, relational joins, and updates
*****************************************************************************/

*------------------------------------------------------------------------------*
* 6.1: Keeping and Dropping Variables
*------------------------------------------------------------------------------*

sysuse auto.dta, clear

// Keep only a specific subset of variables, dropping all others
preserve
keep make price mpg weight foreign
describe
restore

// Drop targeted variables, retaining all others
preserve
drop turn trunk gear_ratio
describe
restore

// Batch drop columns using regular wildcard suffix matches
preserve
drop *ratio
describe
restore

// Batch retain columns using regular wildcard suffix matches
preserve
keep make price mpg *78
describe
restore

/* Note: preserve caches the dataset in memory; restore resets it back */

*------------------------------------------------------------------------------*
* 6.2: Keeping and Dropping Observations
*------------------------------------------------------------------------------*

// Retain exclusively rows matching exact conditional profiles
preserve
keep if foreign == 1
count
restore

// Delete rows matching targeted condition rules
preserve
drop if price > 10000
count
restore

// Filter structural records across joint conditions
preserve
keep if foreign == 1 & mpg > 25
list make price mpg
restore

// Delete records that contain missing values in key analytical fields
preserve
drop if missing(rep78)
count
restore

*------------------------------------------------------------------------------*
* 6.3: Sorting Data
*------------------------------------------------------------------------------*

// Sort rows in ascending sequence order
sort price

// Sort rows sequentially across hierarchically nested groups
sort foreign price

// Sort rows in descending sequence order
gsort -price

// Combine sorting rules to handle both ascending and descending priorities
gsort foreign -price

*------------------------------------------------------------------------------*
* 6.4: Duplicates Management
*------------------------------------------------------------------------------*

// Audit and report duplicate keys within tracking dimensions
duplicates report make

// List specific records that contain matching duplicate configurations
duplicates list make

// Generate flag metrics counting duplicate occurrences
duplicates tag make, generate(dup_flag)

// Purge duplicate records, retaining only the first instance
preserve
duplicates drop make, force
count
restore

*------------------------------------------------------------------------------*
* 6.5: Understanding Wide vs. Long Format
*------------------------------------------------------------------------------*

// Inspection of Wide Format structural frameworks
sysuse bpwide.dta, clear
describe
list in 1/10

// Inspection of Long Format structural frameworks
sysuse bplong.dta, clear
describe
list in 1/20

*------------------------------------------------------------------------------*
* 6.6: Reshaping from Wide to Long
*------------------------------------------------------------------------------*

sysuse bpwide.dta, clear

// Reshape wide format dimensions down into stacked longitudinal configurations
reshape long bp_, i(patient) j(when) string

describe
list in 1/10

*------------------------------------------------------------------------------*
* 6.7: Reshaping from Long to Wide
*------------------------------------------------------------------------------*

sysuse bplong.dta, clear

// Pivot stacked longitudinal rows back out into horizontal wide columns
reshape wide bp, i(patient) j(when) string

describe
list in 1/5

*------------------------------------------------------------------------------*
* 6.8: More Complex Reshaping
*------------------------------------------------------------------------------*

// Build custom multi-period panels to practice advanced reshaping
clear
input patient year measurement1 measurement2
1 2020 120 80
1 2021 122 82
1 2022 118 79
2 2020 130 85
2 2021 128 83
2 2022 125 81
end

// Transform multi-variable tracking setups out into wide matrices
reshape wide measurement1 measurement2, i(patient) j(year)
list

// Collapse wide multi-variable frameworks back down into longitudinal records
reshape long measurement1_ measurement2_, i(patient) j(year)
list

*------------------------------------------------------------------------------*
* 6.9: Appending Datasets (Stacking)
*------------------------------------------------------------------------------*

// Build two separate subset data sheets to practice append merges
sysuse auto.dta, clear
keep if foreign == 0
keep make price mpg weight
save "domestic.dta", replace

sysuse auto.dta, clear
keep if foreign == 1
keep make price mpg weight
save "foreign_cars.dta", replace

// Append rows from another data file directly onto the base data sheet
use "domestic.dta", clear
append using "foreign_cars.dta"

// Append rows while tracking data origin sources using a custom flag variable
use "domestic.dta", clear
append using "foreign_cars.dta", generate(source)
label define source_lbl 0 "Domestic" 1 "Foreign"
label values source source_lbl
tab source

*------------------------------------------------------------------------------*
* 6.10: Merging Datasets
*------------------------------------------------------------------------------*

// Build relational mock databases to practice key matching joins
sysuse auto.dta, clear
keep make price
save "auto_prices.dta", replace

sysuse auto.dta, clear
keep make mpg weight
save "auto_performance.dta", replace

// Execute a precise One-to-One (1:1) relational merge based on primary keys
use "auto_prices.dta", clear
merge 1:1 make using "auto_performance.dta"

// Check tracking codes to verify successful row matches
tab _merge
list if _merge != 3
drop _merge

// Execute a Many-to-One (m:1) relational cross-sectional merge mapping states
clear
input str20 state state_gdp
"California" 3000
"Texas" 1800
"New York" 1700
end
save "state_data.dta", replace

clear
input id str20 state income
1 "California" 50000
2 "California" 60000
3 "Texas" 45000
4 "Texas" 55000
5 "New York" 70000
end
save "individual_data.dta", replace

// Run mapping relational update matches
use "individual_data.dta", clear
merge m:1 state using "state_data.dta"
tab _merge
drop _merge

*------------------------------------------------------------------------------*
* 6.11: Different Types of Merges
*------------------------------------------------------------------------------*

// Execute a One-to-Many (1:m) structural matching hierarchy join
clear
input family_id parent_income
1 80000
2 95000
3 70000
end
save "families.dta", replace

clear
input family_id child_age
1 8
1 12
2 5
2 9
2 14
3 6
end
save "children.dta", replace

// Map macro records to micro child rows
use "families.dta", clear
merge 1:m family_id using "children.dta"
tab _merge
drop _merge

*------------------------------------------------------------------------------*
* 6.12: Merge Options and Best Practices
*------------------------------------------------------------------------------*

// Execute a relational merge that drops non-matching rows automatically
use "auto_prices.dta", clear
merge 1:1 make using "auto_performance.dta", keep(match) nogenerate

// Enforce strict merge validation checks to protect data integrity
use "auto_prices.dta", clear
merge 1:1 make using "auto_performance.dta", assert(match)

*------------------------------------------------------------------------------*
* 6.13: Collapse (Aggregating Data)
*------------------------------------------------------------------------------*

sysuse auto.dta, clear

// Collapse detailed micro records down into macro group summary means
collapse (mean) avg_price=price (median) med_mpg=mpg (count) n=price, by(foreign)
list

display "Module 6 Complete: Data management mastered!"


/*****************************************************************************
* Module 7: Hypothesis Testing and T-Tests
* Dataset: auto.dta, bpwide.dta
* Purpose: Parametric and non-parametric statistical hypothesis inference
*****************************************************************************/

sysuse auto.dta, clear

*------------------------------------------------------------------------------*
* 7.1: One-Sample T-Test
*------------------------------------------------------------------------------*

// Conduct a classic two-sided one-sample t-test against a population norm
ttest price == 6000

// Conduct a directional one-sided upper-tail t-test
ttest price == 6000, upper

// Conduct a directional one-sided lower-tail t-test
ttest price == 6000, lower

*------------------------------------------------------------------------------*
* 7.2: Two-Sample T-Test (Independent Groups)
*------------------------------------------------------------------------------*

// Test for differences in expectations across independent sub-populations
ttest price, by(foreign)

// Run Welch's t-test relaxation adjusting for unequal variances
ttest price, by(foreign) unequal

*------------------------------------------------------------------------------*
* 7.3: Paired T-Test (Same Subjects, Two Conditions)
*------------------------------------------------------------------------------*

sysuse bpwide.dta, clear

// Conduct a paired-sample t-test tracking longitudinal treatment changes
ttest bp_before == bp_after

// Verify mathematical equivalence using a single-sample test on differences
generate bp_change = bp_after - bp_before
ttest bp_change == 0

*------------------------------------------------------------------------------*
* 7.4: Understanding P-Values
*------------------------------------------------------------------------------*

sysuse auto.dta, clear
ttest price, by(foreign)

/* Core decision rules:
   - p-value tracks standard probability of observing sample parameters under H0
   - alpha thresholds dictate critical cutoffs for statistical rejection
*/

*------------------------------------------------------------------------------*
* 7.5: Confidence Intervals
*------------------------------------------------------------------------------*

// Extract formal point bounds for sample tracking averages
mean price
mean price, level(99)

// Contrast estimation bounds across specific target partitions
mean price, over(foreign)

*------------------------------------------------------------------------------*
* 7.6: Effect Size
*------------------------------------------------------------------------------*

// Manually extract parameters to compute standardized Cohen's d magnitudes
summarize price if foreign == 0
scalar mean0 = r(mean)
scalar sd0 = r(sd)
scalar n0 = r(N)

summarize price if foreign == 1
scalar mean1 = r(mean)
scalar sd1 = r(sd)
scalar n1 = r(N)

// Compute the combined pooled standard deviation metric
scalar pooled_sd = sqrt(((n0-1)*sd0^2 + (n1-1)*sd1^2)/(n0+n1-2))

// Isolate the final absolute standardized effect distance coefficient
scalar cohens_d = (mean1 - mean0) / pooled_sd
display "Cohen's d = " cohens_d

*------------------------------------------------------------------------------*
* 7.7: Testing Assumptions
*------------------------------------------------------------------------------*

// Graphic evaluation using distribution normality mapping plots
histogram price, normal name(hist_price, replace)
qnorm price, name(qnorm_price, replace)

// Execute the formal Shapiro-Wilk statistical test for normality
swilk price

// Evaluate variances for homogeneity across independent populations
sdtest price, by(foreign)

*------------------------------------------------------------------------------*
* 7.8: Non-Parametric Alternative: Rank-Sum Test
*------------------------------------------------------------------------------*

// Run the distribution-free Wilcoxon-Mann-Whitney rank-sum test
ranksum price, by(foreign)

*------------------------------------------------------------------------------*
* 7.9: Practical Significance vs Statistical Significance
*------------------------------------------------------------------------------*

// Evaluate whether small statistical errors carry meaningful practical relevance
tabstat price, by(foreign) statistics(mean)

display "Module 7 Complete: Hypothesis testing mastered!"


/*****************************************************************************
* Module 8: Regression Analysis - Part 1 (Simple and Multiple Regression)
* Dataset: auto.dta
* Purpose: OLS modeling estimation, verification, and output exports
*****************************************************************************/

sysuse auto.dta, clear

*------------------------------------------------------------------------------*
* 8.1: Simple Linear Regression
*------------------------------------------------------------------------------*

// Run a bivariate baseline Ordinary Least Squares (OLS) regression model
regress mpg weight

// Retrieve model estimation returns held in hidden system memory
ereturn list
display "R-squared: " e(r2)

*------------------------------------------------------------------------------*
* 8.2: Predicted Values and Residuals
*------------------------------------------------------------------------------*

// Map systematic point predictions based on OLS structural parameters
predict mpg_hat, xb

// Isolate remaining stochastic error residual deviations
predict resid, residuals

// Construct model validation diagnostic plots to verify fit stability
scatter resid mpg_hat, yline(0) title("Residuals vs Fitted Values")

*------------------------------------------------------------------------------*
* 8.3: Multiple Regression
*------------------------------------------------------------------------------*

// Run multivariate OLS regressions to control for confounding factors
regress mpg weight foreign

// Check linear association configurations across distinct predictors
correlate weight length

*------------------------------------------------------------------------------*
* 8.4: Categorical Predictors (Factor Variables)
*------------------------------------------------------------------------------*

// Handle discrete multi-category items using factor variable expansion syntax
regress price i.rep78

// Manually reset reference baselines to clear target groups
regress price ib3.rep78

*------------------------------------------------------------------------------*
* 8.5: Interaction Terms
*------------------------------------------------------------------------------*

// Estimate multi-factor structural slope deviations using interactive terms
regress mpg weight##foreign

// Run a formal Wald test to verify joint cross-factor slope parameter effects
test weight#foreign

// Extract point prediction tracks across interactive cross-slopes
margins foreign, at(weight=(2000(500)4500))
marginsplot, title("Predicted MPG by Weight and Origin")

*------------------------------------------------------------------------------*
* 8.6: Standardized Coefficients (Beta Coefficients)
*------------------------------------------------------------------------------*

// Request standardized beta weights to rank structural predictor impact
regress mpg weight length, beta

*------------------------------------------------------------------------------*
* 8.7: Model Comparison
*------------------------------------------------------------------------------*

// Systematically store structural variations of regression specifications
quietly regress mpg weight
estimates store model1

quietly regress mpg weight foreign
estimates store model2

quietly regress mpg weight foreign length
estimates store model3

// Contrast nested specifications side-by-side in a single summary grid
estimates table model1 model2 model3, stats(N r2 r2_a rmse) star(0.10 0.05 0.01)

*------------------------------------------------------------------------------*
* 8.8: Presenting Regression Results
*------------------------------------------------------------------------------*

// Export publication-ready regression tables with standard errors and stars
esttab model1 model2 model3, b(3) se(3) r2 ar2 ///
    star(* 0.10 ** 0.05 *** 0.01) ///
    title("Regression Results: Determinants of MPG")

display "Module 8 Part 1 Complete: Regression fundamentals mastered!"


/*****************************************************************************
* Module 9: Advanced Regression Topics
* Dataset: auto.dta
* Purpose: OLS specification checks, robust errors, and diagnostics
*****************************************************************************/

sysuse auto.dta, clear

*------------------------------------------------------------------------------*
* 9.1: Regression Assumptions
*------------------------------------------------------------------------------*

// Fit reference model to test econometric assumptions
regress price mpg weight foreign

*------------------------------------------------------------------------------*
* 9.2: Testing for Normality of Residuals
*------------------------------------------------------------------------------*

predict resid_m9, residuals

// Graph residual tracking layouts to spot structural distribution departures
qnorm resid_m9, title("Q-Q Plot of Residuals")

// Run structural Shapiro-Wilk statistical evaluations on error tracks
swilk resid_m9

*------------------------------------------------------------------------------*
* 9.3: Testing for Heteroskedasticity
*------------------------------------------------------------------------------*

// Conduct the Breusch-Pagan Lagrange Multiplier test for constant variance
estat hettest

// Conduct White's general unconstrained variance test
estat imtest, white

*------------------------------------------------------------------------------*
* 9.4: Robust Standard Errors
*------------------------------------------------------------------------------*

// Apply Huber-White sandwich robust standard errors to correct for heteroskedasticity
regress price mpg weight foreign, robust

*------------------------------------------------------------------------------*
* 9.5: Detecting Outliers and Influential Observations
*------------------------------------------------------------------------------*

// Generate standardized internally Studentized outlier measurement metrics
predict rstudent, rstudent

// Calculate Leverage metrics to identify unusual configurations of predictors
predict leverage, leverage

// Calculate Cook's Distance to evaluate observation influence on coefficients
predict cooksd, cooksd

*------------------------------------------------------------------------------*
* 9.6: Dealing with Influential Observations
*------------------------------------------------------------------------------*

// Re-estimate regression equations dropping highly influential records
scalar cook_cut = 4/_N
regress price mpg weight foreign if cooksd <= cook_cut

*------------------------------------------------------------------------------*
* 9.7: Multicollinearity Detection
*------------------------------------------------------------------------------*

// Extract Variance Inflation Factors (VIF) to detect multicollinearity
regress price mpg weight length displacement foreign
estat vif

*------------------------------------------------------------------------------*
* 9.8: Non-Linearity: Polynomial Terms
*------------------------------------------------------------------------------*

// Estimate polynomial relationships using quadratic transformation metrics
generate weight_sq = weight^2
regress price weight weight_sq foreign

// Chart non-linear predictive paths across structural points
margins, at(weight=(2000(100)5000))
marginsplot, title("Predicted Price by Weight (Quadratic)")

*------------------------------------------------------------------------------*
* 9.9: Specification Tests
*------------------------------------------------------------------------------*

// Conduct Ramsey's RESET specification test for omitted functional forms
regress price mpg weight foreign
estat ovtest

*------------------------------------------------------------------------------*
* 9.10: Prediction Intervals
*------------------------------------------------------------------------------*

// Extract forecasting standard errors to map individual prediction limits
predict yhat_pi, xb
predict se_pred, stdp
generate pi_lower = yhat_pi - 1.96*se_pred
generate pi_upper = yhat_pi + 1.96*se_pred

display "Module 9 Complete: Advanced regression diagnostics mastered!"


/*****************************************************************************
* Module 10: Panel Data Analysis (Introduction)
* Dataset: Simulated Longitudinal Panels & nlsw88.dta
* Purpose: Panel declarations, tracking variation, and fixed/random effects
*****************************************************************************/

*------------------------------------------------------------------------------*
* 10.1: Understanding Panel Data Structure
*------------------------------------------------------------------------------*
clear
set seed 12345
set obs 500

*------------------------------------------------------------------------------*
* 10.2: Creating Simulated Panel Data
*------------------------------------------------------------------------------*

// Generate cross-sectional IDs and balanced multi-period time matrices
generate id = ceil(_n/5)
bysort id: generate time = _n

generate ability = rnormal(5, 2)
bysort id: replace ability = ability[1]
generate experience = time - 1
generate training = (runiform() < 0.3)
generate fixed_effect = rnormal(10, 3)
bysort id: replace fixed_effect = fixed_effect[1]

// Build final panel outcome variables
generate wage = 20 + 0.5*experience + 3*training + fixed_effect + rnormal(0,2)

*------------------------------------------------------------------------------*
* 10.3: Declaring Panel Data
*------------------------------------------------------------------------------*

// Declare the cross-sectional and time dimensions of the panel to Stata
xtset id time

// Inspect panel structural balance configurations
xtdescribe

// Decompose variance components into Within and Between tracks
xtsum wage experience training

*------------------------------------------------------------------------------*
* 10.4: Pooled OLS (Ignoring Panel Structure)
*------------------------------------------------------------------------------*

// Estimate baseline unconstrained pooled OLS models
regress wage experience training

*------------------------------------------------------------------------------*
* 10.5: Fixed Effects Regression
*------------------------------------------------------------------------------*

// Estimate within-person changes using the Panel Fixed Effects estimator
xtreg wage experience training, fe
estimates store fe_model

*------------------------------------------------------------------------------*
* 10.6: Random Effects Regression
*------------------------------------------------------------------------------*

// Estimate generalized panel tracks using the Random Effects estimator
xtreg wage experience training, re
estimates store re_model

*------------------------------------------------------------------------------*
* 10.7: Hausman Test (FE vs. RE)
*------------------------------------------------------------------------------*

// Run the Hausman specification test to evaluate FE vs. RE models
hausman fe_model re_model

*------------------------------------------------------------------------------*
* 10.8: Comparing Models
*------------------------------------------------------------------------------*

// Contrast pooled, random effects, and fixed effects outputs side-by-side
esttab pooled re_model fe_model, b(3) se(3) r2 mtitles("Pooled" "RE" "FE")

*------------------------------------------------------------------------------*
* 10.9: Time-Series Operators with Panel Data
*------------------------------------------------------------------------------*

// Leverage lag, lead, and difference tracking operators on active panels
generate wage_lag = L.wage
generate wage_diff = D.wage
generate wage_lead = F.wage

*------------------------------------------------------------------------------*
* 10.10: Panel Data with Time Effects
*------------------------------------------------------------------------------*

// Estimate macro time shocks using multi-period dummy time indicators
xtreg wage experience training i.time, fe

*------------------------------------------------------------------------------*
* 10.11: Practical Example with NLSW88
*------------------------------------------------------------------------------*

sysuse nlsw88.dta, clear
encode industry, generate(ind_id)
generate year = 1988
xtset ind_id year

// Run an operational within-industry summary check
xtreg wage hours ttl_exp tenure married, fe

*------------------------------------------------------------------------------*
* 10.12: When to Use Panel Data Methods
*------------------------------------------------------------------------------*
display "Training Course Complete: All modules executed successfully!"
