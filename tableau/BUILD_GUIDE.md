# Your first Tableau workbook · Indian Health Insurer Scorecard

Start with one question: **How much health insurance premium did Indian insurers earn each year?** In the first exercise you will answer it by dragging two fields onto a blank screen. Save that chart. Everything you build afterwards will go into the same file.

You can do one lesson per sitting. When you see **Save and check**, press **Command + S**, check the result, and come back to the same workbook when you're ready.

| Lesson | What you will have when you finish |
| --- | --- |
| [1. Make your first chart](#lesson-1-make-your-first-chart) | Ten bars, one for each financial year |
| [2. Build Market Overview](#lesson-2-build-market-overview) | A page with market totals, trends, and a year dropdown |
| [3. Build Insurer Deep-Dive](#lesson-3-build-insurer-deep-dive) | A page where choosing a company changes six views |
| [4. Build Scorecard](#lesson-4-build-scorecard) | A ranked list that changes when you move a slider |
| [5. Finish and share](#lesson-5-finish-and-share) | A workbook someone else can open, screenshots, and a portfolio link |
| [Optional claims chart](#optional-claims-chart) | A separate look at how quickly standalone health insurers paid claims |

## Lesson 1. Make your first chart

### Open Tableau and choose one file

The Mac paths in this guide assume the project is in `~/Downloads/scorecard`. If you cloned it somewhere else, browse to **tableau → reference_exports** inside your copy whenever the guide asks you to open a CSV.

1. On your Mac press **Command + Space**. Type **Tableau Public**. Press **Return** to open it.
2. On the start screen look on the left under **Connect**. Click **Text file**. A CSV is a text file containing rows and columns, so this is the right choice for your project.
3. A file window opens. Press **Command + Shift + G**. Paste the folder below, then press **Return**.

   ```text
   ~/Downloads/scorecard/tableau/reference_exports/
   ```

4. Click **insurer_year_wide.csv** once, then click **Open**. This is the only file you need for the first three lessons.
5. Tableau opens the **Data Source** screen. Look at the preview grid at the bottom. **Short Name** is the insurer, **Fy Label** is the financial year, and **Nep Crore** is net earned premium in ₹ crore. One row describes one insurer in one year. The file has 293 rows.
6. At the bottom left, click the tab **Sheet 1**. You should now see a blank white area. This is your first **worksheet**, the page where you build a chart.

### Find four places on the worksheet

| Look here | What you will use it for |
| --- | --- |
| **Data** on the left | Find a field. A field is a column from your CSV or a calculation you create. |
| **Columns** above the white area | Choose what runs from left to right. |
| **Rows** immediately below Columns | Choose what runs from bottom to top. |
| **Marks** beside the white area | Choose how the data looks. **Color** changes colour, **Label** displays a value, and **Tooltip** shows information when you hover. |

A **drag** means click and hold a field name, move the pointer to the named area, and release when that area highlights. A coloured rounded label appears where you dropped it. Tableau calls that label a **pill**. Hover over its right end to find its small menu arrow. If a drag goes wrong, press **Command + Z** to undo it. On a Mac, **Control-click** opens the same menu as a right-click. [Illustrated Tableau guide to dragging fields](https://help.tableau.com/current/pro/desktop/en-us/buildmanual_dragging.htm)

### Draw the bars

1. Double-click the **Sheet 1** tab at the bottom. Type **Market trend** and press **Return**.
2. In the Data pane find **Fy Label**. If the list is long, use the search box above the fields. Drag **Fy Label** onto **Columns**. Across the chart you should see FY2016 through FY2025. An `Abc` placeholder at this point is normal. Clear your search to see the other fields again.
3. Find **Nep Crore**. Drag it onto **Rows**. You should see **SUM(Nep Crore)** on that shelf. **SUM** means “add up”. Tableau has added the insurers' premiums separately for each year. If it says **CNT** or **Count**, use [the field-type fix below](#if-something-looks-wrong).
4. Find the dropdown at the top of the **Marks** card, usually labelled **Automatic**. Click it and choose **Bar**. There should be ten vertical bars.
5. Hover over the FY2025 bar. The little box that appears is the tooltip. The premium should be around **97,545.47**. Hover over FY2016 and you should see around **20,456.57**. FY2025 means the financial year ending in March 2025.
6. Double-click the vertical axis, the scale with numbers beside the bars. In **Edit Axis**, type **Net earned premium (₹ crore)** in the title box. Close the dialog.
7. Go to **File → Save As**. Name the workbook **health_insurer_scorecard**. Choose the project's **tableau** folder as the location. If the save window offers a file type, choose **Tableau Packaged Workbook (.twbx)**. A workbook holds all your charts and dashboards.

**Save and check.** Your screen has one chart, ten years, and a much taller last bar than first bar. You can stop here for today. Next time, open the workbook you saved to continue.

## Lesson 2. Build Market Overview

The first finished dashboard will answer two questions. The three large numbers at the top describe **one selected year**. The charts below show **all ten years**, so the reader can put that year in context.

### Make a box that shows one number

1. In the top Mac menu choose **Worksheet → New Worksheet**. A blank tab appears. Double-click its tab, type **Market premium**, and press **Return**. Use this same method wherever this guide asks you to make a new sheet.
2. On the Marks card open **Automatic** and choose **Text**. Drag **Nep Crore** from the Data pane onto the **Text** button on that card. Leave Columns and Rows empty. You will see one number summing the whole file.
3. Find the **Filters** shelf to the left of the chart, above Marks. Drag **Fy Label** onto it. In the list of years, select only **FY2025** and click **OK**. If every year is ticked, click **None** first. The number should become approximately **97,545**.
4. Make it readable. Control-click **Nep Crore** in the **Data pane** and choose **Default Properties → Number Format**. Choose **Number (Custom)**, set **Decimal places** to **0**, and enable the thousands separator. Click **OK**. This formats future uses of the same field too.
5. Click **Text** on the Marks card. Open the **…** button beside the label text if it appears. Select the existing value placeholder and choose a larger font, around 24 points. Leave the placeholder in the box so it continues showing the real number. Click **OK**.
6. Double-click the title above the number. Replace the displayed title with **Net earned premium (₹ crore)**. Click **OK**. The tab at the bottom is still named **Market premium**, which helps you find it later.

### Make your first formula

A **calculated field** gives Tableau a new value to work with. Here you want the total industry premium for each year, even when a later chart displays one insurer.

1. Stay on the **Market premium** worksheet. In the top menu click **Analysis → Create Calculated Field**. A small editor opens.
2. In the **name** box, replace the suggested name with **Industry NEP (Rs cr)**. Copy only the line below into the large formula box.

   ```text
   { FIXED [Year Key] : SUM([Nep Crore]) }
   ```

3. Wait for the editor to say the calculation is valid. Click **OK**. Look in the Data pane for your new field. Read the formula as “for each financial year, add up all the premiums”. The square brackets tell Tableau which fields to use.
4. If Tableau underlines a name in red, look for the corresponding field in your Data pane. For example, your copy may show **NEP Crore** or the original **nep_crore**. In the formula editor, remove the underlined reference, start typing the field's name, and choose the matching suggestion. Keep the brackets and other punctuation Tableau inserts.

Create the next four fields **one at a time**. For each, open **Analysis → Create Calculated Field**, type the bold name, paste the formula beneath it, and click **OK**.

**Industry Claims (Rs cr)** adds up incurred claims within each year.

```text
{ FIXED [Year Key] : SUM([Claims Crore]) }
```

**Industry ICR %** calculates the incurred claims ratio. If the industry incurred ₹87 in claims for every ₹100 of premium earned, this field shows 87. Each annual total repeats on the insurer rows. MIN picks one copy when the view shows a single year per mark.

```text
100 * MIN([Industry Claims (Rs cr)]) / MIN([Industry NEP (Rs cr)])
```

**Insurers Reporting** counts the different insurers with positive premium. COUNTD means “count distinct”, so each insurer is counted once in the selected year.

```text
COUNTD(IF [Nep Crore] > 0 THEN [Insurer Id] END)
```

**Market Share** divides the premium of the group you are viewing by the total market premium for that year. You will put Sector on the chart to choose the groups.

```text
SUM([Nep Crore]) / MIN([Industry NEP (Rs cr)])
```

### Make two more number cards

1. Control-click the **Market premium** tab at the bottom. Click **Duplicate**. The copy carries over the FY2025 filter and the text formatting. Double-click the new tab and rename it **Market ICR**.
2. On the copy's **Marks** card find the pill **SUM(Nep Crore)**. Open the pill's menu and choose **Remove**. Drag **Industry ICR %** from the Data pane onto **Text**. Change the title above the number to **Industry claims ratio**. If the old premium label still shows, use **Text → … → Insert** to insert the new measure into the label.
3. Format the percentage. Control-click **Industry ICR %** in the Data pane and choose **Default Properties → Number Format → Number (Custom)**. Set **1** decimal place and type **%** into **Suffix**. The formula already multiplied by 100. The FY2025 card should now read **87.0%**.
4. Return to the original **Market premium** tab. Duplicate it again and rename this copy **Reporting insurers**. Remove **SUM(Nep Crore)** from its Marks card, then drag **Insurers Reporting** to **Text**. Edit the title to **Insurers reporting premium**. It should display **31**.

### Add the claims-ratio line to your ten bars

1. Click the **Market trend** tab you saved in Lesson 1. Drag **Industry ICR %** to the empty space on the **Rows** shelf just to the right of **SUM(Nep Crore)**. You should see two charts, one above the other.
2. Click the arrow on the new **AGG(Industry ICR %)** pill and choose **Dual Axis**. This places both drawings in the same chart. **AGG** means your formula already tells Tableau how to combine rows.
3. Look at the Marks area. It now has **All** and a separate card for each measure. Click **SUM(Nep Crore)** and choose **Bar**. Then click the **Industry ICR %** card and choose **Line**. Click **Color** on the line's card and choose a colour easy to see against the bars.
4. Double-click the right-hand axis and title it **Industry claims ratio (%)**. Keep the left scale in crore and the right scale in percent. Leave **Synchronize Axis** unchecked. At FY2025 the bar represents **₹97,545 crore**, while the line represents **87.0%**. [Tableau's illustrated guide to two axes](https://help.tableau.com/current/pro/desktop/en-us/multiple_measures.htm)

### Show how public, private, and standalone insurers share the market

1. Make a new worksheet and name it **Sector share**. Drag **Fy Label** to Columns and **Market Share** to Rows. Each year currently includes all insurers, so every bar reaches the same height.
2. On Marks choose **Bar**. Drag **Sector** onto **Color**. The bars split into coloured pieces. In the top menu choose **Analysis → Stack Marks → On** if the pieces overlap.
3. Control-click **Market Share** in the Data pane. Choose **Default Properties → Number Format → Percentage** with **1** decimal. This field stores 0.40 for a 40% share, so Tableau's Percentage format is appropriate here.
4. Hover over the **Public** piece in FY2025. You should see **40.0%**. Hover over Public in FY2016 and expect **67.4%**. Each year's three pieces together represent the whole market.

### Arrange your first dashboard and make one dropdown work

1. At the **bottom** of Tableau, hover over the small icons beside the sheet tabs until the tooltip reads **New Dashboard**. Click it. Double-click the new tab and name it **Market Overview**. The left panel now lists your worksheets.
2. In the left panel under **Size**, open the size menu, choose **Fixed size**, and set width **1400** and height **900**. Under **Objects**, choose **Tiled**. Tiled items snap together as you place them. Tick **Show dashboard title** to display the page name.
3. Drag **Market premium** from the list of sheets to the blank dashboard. Drag **Market ICR** toward the **right edge** of that first card. Release when the shaded preview covers the right side. Drag **Reporting insurers** to the right of Market ICR the same way. You should have three cards side by side.
4. Drag **Market trend** slowly toward the **bottom edge of the entire dashboard**. Release when the shaded area stretches across the width below all three cards. Drag **Sector share** beneath Market trend. Drag the borders to give the charts more height than the cards. If an item lands beside the wrong sheet, undo once and try the drop again. [Tableau dashboard examples with pictures](https://help.tableau.com/current/pro/desktop/en-us/dashboards_create.htm)
5. On the dashboard, click inside the **Market premium** card. At its upper-right edge click the small down arrow and choose **Filters → Fy Label**. A separate filter card appears. If it's already visible, use the existing one.
6. Move the pointer over the **filter card's own title**. Click its menu arrow and select **Single Value (dropdown)**. From the same menu choose **Customize** and untick **Show “All” Value** if available.
7. Open the filter card menu again. Choose **Apply to Worksheets → Selected Worksheets**. Tick exactly **Market premium**, **Market ICR**, and **Reporting insurers**. Click **OK**. If Tableau warns that it will replace existing filters on the two duplicates, accept. You want the same year selection on all three. [Tableau's guide to sharing a filter](https://help.tableau.com/current/pro/desktop/en-gb/filtering_global.htm)

**Save and check.** Change the dropdown to FY2016. The three cards should show **₹20,457 crore**, **102.2%**, and **24**. Both charts should still show ten years. Return to FY2025 and expect **₹97,545 crore**, **87.0%**, and **31**. You have finished your first dashboard.

## Lesson 3. Build Insurer Deep-Dive

Imagine someone clicks **Tata AIG** and asks, “How much premium did this company earn? What happened to its claims? How does it compare with the industry?” This page will have a company dropdown. The top numbers show the latest year. The charts underneath show the company's history.

### Set up one company and calculate its figures

1. From an existing **worksheet**, make a **new blank worksheet**. Name it **Insurer premium**. Starting with a blank sheet gives this page its own filters. The Data pane should still show the annual file.
2. Drag **Short Name** from the Data pane to **Filters**. In the dialog click **None** if needed, search for **Tata AIG**, tick it, then click **OK**. This filter means “use rows for this insurer”.
3. Create the following three calculated fields using the editor from Lesson 2. Enter one name and one formula per visit to **Analysis → Create Calculated Field**.

**ICR %** is the ratio for the insurer you select.

```text
100 * SUM([Claims Crore]) / SUM([Nep Crore])
```

**Latest Year?** asks whether a row belongs to the newest year in the file. Each row receives True or False.

```text
[Year Key] = { FIXED : MAX([Year Key]) }
```

**Event Year?** gives a readable label to the project's event flag. The CSV marks years affected by corporate events, including mergers, with 1.

```text
IF [Is Event Year] = 1 THEN "Corporate event year" ELSE "Other year" END
```

4. Drag **Latest Year?** to **Filters**. Select **True** and click **OK**. You should now see two pills on Filters: **Short Name** and **Latest Year?**.
5. On Marks choose **Text** and drag **Nep Crore** to **Text**. Double-click the title and type **Latest FY premium (₹ crore)**. Tata AIG should show **2,285**.
6. Duplicate the **Insurer premium** tab and rename the copy **Insurer ICR**. Remove its **SUM(Nep Crore)** Text pill and drag **ICR %** to Text. Format **ICR %** as Number (Custom), 1 decimal, suffix %. Title the card **Latest FY claims ratio**. The value should be **80.7%**.
7. Duplicate the original **Insurer premium** tab once more. Name the copy **Insurer growth**. Remove its premium pill and drag **Cagr 5y Pct** to Text. Open that pill's menu → **Measure → Average**. Format the field with 1 decimal and a % suffix. Title it **5-year annualised premium growth**. You should see **35.8%**. This estimates how much premium grew per year over the five-year period.

### Make a company premium chart and mark unusual years

1. Make a **new blank worksheet** named **Insurer premium history**. Drag **Short Name** to Filters and select only **Tata AIG**. Leave the year unrestricted so this chart can show the full history.
2. Drag **Fy Label** to Columns. Drag **Nep Crore** to Rows. Choose **Bar** on Marks. You should see ten bars for Tata AIG.
3. Drag **Event Year?** to **Color**. Later, when you choose an insurer with a flagged year, that bar will have a different colour.
4. Drag **Yoy Growth Pct** onto **Tooltip**. Open that pill's menu on the Marks card and choose **Measure → Average**. Format the field as Number (Custom), 1 decimal, suffix %. Hover over FY2025. The box should include **21.4%**, the change in Tata AIG's premium from the previous year. A blank in the earliest year is expected because there is no earlier observation for comparison.

### Draw three claims-ratio lines on the same chart

1. Make a new worksheet called **ICR history**. Filter **Short Name** to **Tata AIG**. Drag **Fy Label** to Columns.
2. Look in the Data pane for **Measure Values**. Tableau supplies this field as a way of displaying several numbers on the same chart. Drag it to **Rows**. A **Measure Values** card appears with a list of pills. The chart may look messy for a moment.
3. Find Tableau's other built-in field **Measure Names**. Drag it onto **Filters**. In the list, click **None**, then tick **ICR %**, **Icr Avg 3y Pct**, and **Industry ICR %**. Click **OK**. These mean this year's company ratio, the company's three-year average, and the industry ratio.
4. Look at the Measure Values card. If any of the three fields is missing, drag it there from the Data pane. On the **Icr Avg 3y Pct** pill choose **Measure → Average**. The other two calculations display as AGG.
5. Drag **Measure Names** from the Data pane onto **Color**. Choose **Line** on Marks. There should be three entries in the colour legend. Hover over the FY2025 points: company **80.7%**, three-year average **81.2%**, industry **87.0%**. The three-year line can start later because it needs three observations.
6. To show the scorecard's reference range, click **Analytics** beside **Data** on the left. Drag **Reference Band** over the chart. When the drop targets appear, release it on **Table**. In the dialog set the **Band From** value to **Constant** and enter **60**. Set **Band To** to **Constant** and enter **100**. Use a light fill so the lines remain visible. Click **OK**. Click **Data** again to return to your fields.

### Draw the premium rank

1. Make another blank worksheet named **Premium rank history**. Filter **Short Name** to **Tata AIG**. Put **Fy Label** on Columns and **Premium Rank** on Rows.
2. Open the **Premium Rank** pill's menu and choose **Measure → Average**. Select **Line** on Marks. Here a smaller number means a higher rank: rank 1 is the insurer with the most premium that year.
3. Double-click the vertical axis to open **Edit Axis**. Tick **Reversed** and close the dialog. The better ranks are now near the top. Hover over FY2025 and look for rank **13**.

### Assemble and format the Insurer Deep-Dive dashboard

Start here once your six deep-dive worksheet tabs are ready. You will use the same **1200 × 760** page and **Floating** placement as your formatted Market Overview. The company selector goes at the top right, the three headline numbers go underneath, the claims-ratio chart spans the middle, and the two smaller charts share the bottom row.

![Design reference for the Insurer Deep-Dive dashboard with Tata AIG selected](previews/02-insurer-deep-dive.png)

#### 1. Open a blank dashboard and set its size

1. Save your current work using **File → Save**. If Tableau is showing the dashboard without editing controls, press **Esc**.
2. At the bottom, next to the worksheet tabs, hover over the small icons until you see **New Dashboard**. Click it. Double-click the new tab, type **Insurer Deep-Dive**, and press **Return**.
3. In the left **Dashboard** panel, open **Size**. Choose **Fixed size**, width **1200**, height **760**. Untick **Show dashboard title**. You will add a title and subtitle together in the next step.
4. Under **Objects**, click **Floating**. This lets you position each item by typing four numbers. **X** is the distance from the left edge, **Y** the distance from the top, **W** the width, and **H** the height. All four use pixels.
5. To match Market Overview, open **Format → Dashboard → Dashboard Shading**. Choose your pale grey-green background. On a Mac, the RGB values are **245, 246, 242**. Close the Format pane to get back to the sheet list.

#### 2. Place the title, then learn the positioning method with one card

1. Under **Objects**, drag **Text** onto the empty page. Type **Insurer Deep-Dive**, press Return, and type **Health insurance trends for the selected insurer, FY2016–FY2025**. Select just the first line and set it to **22 pt bold**. Use **11 pt regular** for the second line. Left-align both and click **OK**.
2. Click the edge of the text object once to select it. At the top of the left panel click **Layout**. Under **Position** enter **X 24, Y 12**. Under **Size** enter **W 810, H 70**. Press Return after each entry. Your heading should now sit at the top left.
3. Click **Dashboard** beside Layout to see your worksheets again. Drag **Insurer premium** from the Sheets list onto the page. Select it, return to **Layout**, and enter **X 24, Y 94, W 372, H 88**. This is the first number card.
4. Click the little **▼** on the selected card's upper-right edge and choose **Fit → Entire View**. Look for **2,285** with Tata AIG selected. If its position boxes are greyed out, open the same menu and tick **Floating**.
5. Repeat the same drag, select, and position steps for the other five worksheets. Use the worksheet names in the first column to choose the correct tab. The two bottom charts have equal widths and a 16-pixel gap.

| Object to place | X | Y | W | H |
| --- | ---: | ---: | ---: | ---: |
| Title and subtitle | 24 | 12 | 810 | 70 |
| Company dropdown (add in step 4) | 930 | 16 | 246 | 64 |
| Insurer premium | 24 | 94 | 372 | 88 |
| Insurer ICR | 414 | 94 | 372 | 88 |
| Insurer growth | 804 | 94 | 372 | 88 |
| ICR history | 24 | 196 | 1152 | 258 |
| Insurer premium history | 24 | 468 | 568 | 262 |
| Premium rank history | 608 | 468 | 568 | 262 |

**Check the layout.** All three number cards should start at the same height. The left edge of the large chart should line up with the first card. The two charts below should end at the same height. If a legend appeared automatically and covers a chart, you can move it aside while formatting.

#### 3. Format the three headline numbers

1. Click the **Insurer premium** worksheet tab at the bottom. On **Marks**, click the square **Text** button, then **…** beside the label text. Find the value placeholder inside angle brackets. If the box is empty, use **Insert** in the editor and choose the premium measure already on Text.
2. Click immediately **before** the placeholder. Type **Latest FY premium (₹ crore)** and press Return. You should have a heading on the first line and Tableau's existing value placeholder on the second. Select the heading and set it to **11 pt regular**. Select the placeholder and set it to **24 pt bold**. Left-align both and click **OK**.
3. Repeat on **Insurer ICR** with the heading **Latest FY claims ratio**, then on **Insurer growth** with **5-year annualised premium growth**. Keep each worksheet's own value placeholder. The growth field here uses reported premiums. The later Scorecard page uses merger-adjusted growth.
4. Return to the **Insurer Deep-Dive** dashboard. On each of the three cards, open **▼** and untick **Title** if you see a heading twice. Choose **Fit → Entire View**. In **Layout**, set **Background** to white and **Inner Padding** to **8** on all sides. Inner padding is the space between the edge and the text.
5. With **Tata AIG** selected, read the cards left to right. Expect **2,285**, **80.7%**, and **35.8%**. If you see `####`, first check for a duplicate title and set the card to Entire View. If the number is still clipped, open its worksheet and choose **Format → Cell Size → Wider**.

#### 4. Make one company dropdown control all six sheets

1. On the dashboard click inside the **Insurer premium** card. Open its **▼ → Filters → Short Name**. A control listing insurer names appears. If the control is already visible, click that control to select it.
2. Open the **control's own ▼**, beside its title. Choose **Single Value (dropdown)**. In **Customize**, untick **Show “All” Value** if available. Choose **Edit Title**, type **Choose an insurer**, and click **OK**.
3. With the control selected, tick **Floating** in its menu if necessary. On the **Layout** tab set **X 930, Y 16, W 246, H 64**. The dropdown should sit to the right of the dashboard heading.
4. Open the dropdown card's **▼ → Apply to Worksheets → Selected Worksheets**. Tick **Insurer premium**, **Insurer ICR**, **Insurer growth**, **ICR history**, **Insurer premium history**, and **Premium rank history**. Leave all the **Market** worksheets unticked. Click **OK**. If Tableau asks to replace the existing Short Name filters, accept.
5. The three headline cards already use **Latest Year? = True**. Keep that filter on those three worksheets only. The charts need all years. Keep **Short Name** as an ordinary filter so the industry line can still use the full market. If the Short Name pill's worksheet menu offers **Add to Context**, leave it as it is. [How Tableau applies filters to the industry calculation](https://help.tableau.com/current/pro/desktop/en-us/calculations_calculatedfields_lod_filters.htm)

**Try it now.** Switch to **HDFC ERGO General**, then back to **Tata AIG**. Watch the cards, premium bars, and rank line change. If one sheet ignores the selector, repeat step 4 and tick that sheet.

#### 5. Style the three charts to match the preview

**Middle chart — ICR history**

1. Open the **ICR history** worksheet. Double-click its title and enter **Claims ratio against the industry**. Use **15 pt bold**, left aligned. If you cannot see a title, enable **Worksheet → Show Title**. If **Fy Label** appears above the plot, Control-click those words and choose **Hide Field Labels for Columns**. The years should still appear below the chart.
2. Open the colour legend's menu and choose **Edit Colors**. Assign **ICR %** (selected insurer) teal **RGB 25, 121, 103**; **Icr Avg 3y Pct** (its three-year average) blue **74, 112, 150**; and **Industry ICR %** amber **188, 105, 46**. Click **OK**.
3. Give the reader a key that fits across the page. In the chart title editor, press Return after the title and add a short **10 pt** second line: **Selected insurer   •   3-year average   •   Industry   |   Shaded range: 60–100%**. Colour the first three labels to match their lines. Use **Selected insurer** so the wording stays correct when somebody chooses another company.
4. If the band is too dark, Control-click the reference band in the plot and choose **Edit**. Keep its boundaries at **60** and **100**, and choose a pale fill. Return to the dashboard. With the coloured key in the title, you can select the separate **Measure Names** legend and use its **▼ → Remove from Dashboard** to free up space.

**Bottom left — Insurer premium history**

1. On this worksheet, double-click the title and enter **Net earned premium (₹ crore)**. Use **15 pt bold**. Add a second line in **10 pt**: **Highlighted bars mark corporate event years**.
2. Use the dashboard dropdown to select **HDFC ERGO General**, then return to the premium history worksheet. This insurer has a flagged year, so both event categories are available in its colour legend. In **Edit Colors**, choose teal **25, 121, 103** for **Other year** and amber **188, 105, 46** for **Corporate event year**. If your event labels have different names, match them by their meaning.
3. Hover over the **FY2021** bar. Check that the tooltip shows the event label and premium growth of **266.1%**. If the narrow chart feels crowded, keep year-on-year growth on **Tooltip** and leave the bars free of text labels.

**Bottom right — Premium rank history**

1. Open **Premium rank history**. Set its title to **Premium rank**, **15 pt bold**. Add a **10 pt** second line: **Rank 1 is the largest insurer by premium**.
2. On the **Marks** card choose **Color** and set the line to blue **74, 112, 150**. Double-click the vertical axis and check **Reversed**. A smaller rank number should appear higher up the chart.
3. Return to the dashboard. Set all three chart objects to **Fit → Entire View**, with a white background and **8 px inner padding**. Keep their chart titles visible. Hide any extra floating event legend if it obscures the bars and the chart subtitle already explains the highlight.

#### 6. Test and save the page

| What to do | What you should see |
| --- | --- |
| Select **Tata AIG** and hover over FY2025 in the middle chart. | Company **80.7%**, three-year average **81.2%**, industry **87.0%**. |
| Hover over Tata AIG's FY2025 premium bar and rank point. | Annual premium growth **21.4%** in the bar tooltip and premium rank **13**. The **35.8%** on the top card is growth annualised over five years. |
| Select **HDFC ERGO General**. | The FY2021 bar is highlighted. Its tooltip shows **266.1%** annual growth. The FY2025 **industry** line still reads **87.0%**. |
| Return to **Market Overview** and select FY2025. | It still shows the whole market: **₹97,545 crore**, **87.0%**, **31** insurers. |

Return to **Insurer Deep-Dive**, select **Tata AIG**, and choose **File → Save**. You are ready to move on when selecting an insurer changes all six company views and preserves the industry benchmark.

## Lesson 4. Build Scorecard

This page asks, “Who ranks highest if I care more about stability or growth?” Your SQL project has already calculated three component scores for each eligible insurer. You will give readers three sliders so they can choose how much each component counts.

![Scorecard design reference with three sliders, eight ranked bars and a detail table](previews/03-scorecard.png)

Follow this lesson in two sittings if you like. First build **Score bars**, **Score details**, and **Score check** and use the sliders on a worksheet. Then follow [Assemble and format the Scorecard dashboard](#assemble-and-format-the-scorecard-dashboard) to place those pieces on a **1200 × 760** page. The preview shows eight bars and the first five table rows. Your workbook will let the reader scroll through all 24 table rows.

### Open the second file in the same workbook

1. Make a new blank worksheet and name it **Score bars**. At the top of Tableau click **Data → New Data Source**. Under Connect choose **Text file**.
2. In the file picker, press **Command + Shift + G**, paste `~/Downloads/scorecard/tableau/reference_exports/`, and press **Return**. Select **scorecard.csv** and click **Open**. Adding a separate data source keeps the 24 ranked insurers in this file separate from the 293 historical records in the first file.
3. Click the **Score bars** tab again. At the top of the Data pane click the source whose name contains **scorecard**. Search its fields for **Icr Fit Score**, **Stability Score**, and **Growth Score**. Seeing all three tells you the right source is selected. Clear the search.
4. Read one example before adding a slider. Tata AIG has about **100** points for claims-ratio fit, **82.61** for stability, and **69.57** for growth. Giving those scores 40%, 30%, and 30% of the vote gives **85.65** points. That is the answer your first slider setup should reproduce.

### Make the three sliders

A **parameter** is a value the reader can change. First you create the three values. Then you write the formula that uses them.

1. On **Score bars**, Control-click an **empty space in the Data pane** and choose **Create Parameter**. You can also find this command in the small menu at the top of the Data pane.
2. In **Name**, type **Weight ICR**. Set **Data type** to **Integer** (whole number). Under **Allowable values**, select **Range**. Enter **0** for minimum, **100** for maximum and **5** for step size. Enter **40** for **Current value**. Click **OK**. Readers can now choose values such as 35, 40, or 45.
3. Open **Create Parameter** again. Name the second one **Weight Stability**. Use Integer, Range, minimum 0, maximum 100, step 5, and current value **30**. Click **OK**.
4. Create the third one as **Weight Growth**. Use the same settings as Weight Stability, including current value **30**. Click **OK**.
5. Find the **Parameters** area in the Data pane. Control-click **Weight ICR** and choose **Show Parameter**. Do the same for **Weight Stability** and **Weight Growth**. Three controls should appear beside the worksheet. Use the menu on each control to choose **Slider** if another display style appears.

### Tell Tableau how to combine the three scores

On **Score bars**, with the **scorecard** source selected, use **Analysis → Create Calculated Field** once for each field below. Type the bold name in the name box and paste the code in the formula box. Click **OK** before starting the next field.

**Weight Total** adds the reader's three settings.

```text
[Weight ICR] + [Weight Stability] + [Weight Growth]
```

**Weighted Score** multiplies each component by its chosen weight and divides by the total weight. If the reader sets everything to zero, the formula leaves the score blank.

```text
IF [Weight Total] > 0 THEN
    ([Weight ICR] * [Icr Fit Score]
     + [Weight Stability] * [Stability Score]
     + [Weight Growth] * [Growth Score]) / [Weight Total]
END
```

**Rank (live)** gives the highest current score rank 1. The word “live” reminds you that this value changes with the sliders.

```text
RANK(AVG([Weighted Score]), 'desc')
```

**Check vs SQL** measures the difference between Tableau's result and the score already calculated in SQL. You will use it with the original 40/30/30 weights.

```text
AVG([Weighted Score]) - AVG([Total Score])
```

### Build the ranked bars

1. On **Score bars**, drag **Short Name** to **Rows**. The insurer names should appear down the left. Drag **Weighted Score** to **Columns**. Choose **Bar** on Marks. Open the Weighted Score pill's menu and choose **Measure → Average**.
2. To put the highest scorer first, open the menu on **Short Name** on Rows and choose **Sort**. Set **Sort By** to **Field**, **Sort Order** to **Descending**, **Field Name** to **Weighted Score**, and **Aggregation** to **Average**. Close the dialog. This ties the order to the score whenever a slider changes.
3. Drag **Sector** onto **Color**. Drag **Weighted Score** again from the Data pane onto **Label**. On its Label pill choose **Measure → Average**. Set the field's default number format to **Number (Custom)** and **1** decimal. You should see Tata AIG at the top with **85.7**.
4. Double-click the horizontal axis. Under **Range** select **Fixed** and enter **0** as the start and **100** as the end. Title the axis **Weighted score out of 100**. Close the dialog. A movement from 80 to 90 will now occupy the same distance at every slider setting.
5. Drag **Icr Fit Score**, **Stability Score**, and **Growth Score** individually onto **Tooltip**. Hover over Tata AIG to check its three components. To see the effect of the controls, set ICR to **0**, stability to **0**, and growth to **100**. **Magma HDI** should move to first. Return the values to **40/30/30**.

### Build the table under the bars

The bars answer “Who leads?” The table lets a reader see why. Make the table one column at a time so you can tell which number you just added.

1. Create a new worksheet called **Score details**. Click the **scorecard** source in the Data pane. Drag **Short Name** to Rows. You should see the names of 24 insurers.
2. Drag the built-in **Measure Names** to Columns. On Marks choose **Text** and drag **Measure Values** to **Text**. The page fills with numeric columns. Each item in the Measure Values card supplies one of those columns.
3. Drag **Measure Names** from the Data pane to **Filters**. In the dialog click **None**. Select the fields listed below and click **OK**. If a calculated field you selected is missing from the table, drag it from the Data pane onto the Measure Values card and include it in the Measure Names filter.
4. Arrange the pills on the **Measure Values** card in the order below. Click and hold a pill, move it up or down, and release at the insertion line. For each imported number and **Weighted Score**, use the pill menu → **Measure → Average**. **Rank (live)** already has its own calculation.

   | Field to select | What the reader sees | Format |
   | --- | --- | --- |
   | Rank (live) | Rank at the current weights | Whole number |
   | Nep Crore | Latest annual premium | Whole number, thousands separator |
   | Icr Avg 3y Pct | Average claims ratio for three years | 1 decimal, % suffix |
   | Icr Fit Score | Points for being near the project's preferred claims ratio | 1 decimal |
   | Icr Sd Pts | How much the claims ratio varied over five years | 1 decimal, label in percentage points |
   | Stability Score | Points for how steady the claims ratio was | 1 decimal |
   | Cagr 5y Pro Forma Pct | Five-year annualised growth after accounting for mergers | 1 decimal, % suffix |
   | Growth Score | Points for growth compared with the other ranked insurers | 1 decimal |
   | Weighted Score | Final score at the current weights | 1 decimal |

5. Click the menu on **Rank (live)** inside Measure Values. Choose **Edit Table Calculation**. Under **Compute Using** choose **Specific Dimensions**. Tick **Short Name** and leave other dimensions unticked. This tells Tableau to compare each insurer with the other names down the table. Close the dialog.
6. Open the **Short Name** menu on Rows. As you did for the bars, choose **Sort → Field → Descending**, field **Weighted Score**, aggregation **Average**. Under the default weights the first three rows should be **Tata AIG**, **Future Generali**, **Zuno**, with ranks **1**, **2**, **3**. If all the ranks read 1, return to step 5.
7. To make a header easier to read, Control-click the displayed measure heading and use **Edit Alias** if available. For instance, the reader will understand **5-year adjusted growth** more readily than **Cagr 5y Pro Forma Pct**. You can widen a column by dragging the boundary between its headings.

### Compare your result with SQL

1. Make a new worksheet named **Score check**. Select the scorecard source. Drag **Short Name** to Rows, choose **Text** on Marks, and drag **Check vs SQL** to Text.
2. Format **Check vs SQL** as Number (Custom), **2** decimal places. With **40/30/30** on the sliders, every row should be zero to two decimal places. A signed zero can appear because the exported components were rounded. A visible difference such as 2.50 means you should check the weights and the formula.
3. Leave this tab in your file so you can repeat the check. The two sheets you will give the reader are **Score bars** and **Score details**.

### Assemble and format the Scorecard dashboard

Have the three worksheets ready before starting. **Score bars** and **Score details** go on the dashboard. **Score check** stays in the workbook so you can verify the results. Click **File → Save** to save locally before arranging the page.

#### 1. Show the leading eight bars and keep the full table

1. Click the **Score bars** worksheet tab. Set the three sliders to **40** for ICR, **30** for stability, and **30** for growth.
2. Find **Short Name** in the Data pane. Drag a fresh copy onto the **Filters** shelf. Keep the existing Short Name pill on Rows. In the filter window open the **Top** tab and select **By field**.
3. Set the four choices to **Top**, **8**, **Weighted Score**, **Average**. Click **OK**. In the filter pill's menu, keep **Apply to Worksheets → Only This Worksheet**. Now the bars show the leaders for the reader's current weights. The table and SQL check still compare all 24 insurers. [Tableau's illustrated Top N filter example](https://help.tableau.com/current/guides/get-started-tutorial/en-us/get-started-tutorial-drilldown.htm)
4. At default weights, read down the bars. **Tata AIG** leads with **85.7**, **Future Generali** has **84.3**, and the eighth bar is **Bajaj Allianz** at **70.0**. If a different insurer appears first, open the **Short Name** pill on Rows → **Sort**, then choose **Field**, **Descending**, **Weighted Score**, and **Average**.
5. Click **Score details**. Scroll to the bottom and confirm you can reach rank **24**. Then scroll back to the top. If only eight insurers appear here, return to the Short Name filter on **Score bars** and check its worksheet scope.

#### 2. Create a page the same size as your first two dashboards

1. At the bottom of Tableau, hover over the small icons beside the sheet tabs. Click **New Dashboard**. Double-click the new tab, type **Scorecard**, and press **Return**.
2. In the left **Dashboard** panel, open **Size → Fixed size**. Enter width **1200** and height **760**. Untick **Show dashboard title** because you will add your own title and subtitle together.
3. Choose **Format → Dashboard → Dashboard Shading** and select the pale background used on your other pages. For the preview shade, choose **More Colors → Color Sliders → RGB Sliders** and enter **245, 246, 242**. Close the Format pane.
4. Back in the Dashboard panel under **Objects**, click **Floating**. Each item you add can now be given its own position. Select the item, open **Layout** on the left, and type its **X** distance from the left, **Y** distance from the top, **W** width, and **H** height. Press Return after each value. If X and Y are greyed out, select the item's **▼** menu and tick **Floating**.

Use this placement table as you work through the next steps. The title, the three controls, the chart, and the table line up with the margins on your Insurer Deep-Dive page.

| Object | X | Y | W | H |
| --- | ---: | ---: | ---: | ---: |
| Page title and subtitle | 24 | 12 | 1152 | 68 |
| Weight ICR control | 24 | 92 | 372 | 76 |
| Weight Stability control | 414 | 92 | 372 | 76 |
| Weight Growth control | 804 | 92 | 372 | 76 |
| Bar chart heading | 24 | 182 | 690 | 48 |
| Sector key, a Text object | 714 | 182 | 462 | 48 |
| Score bars worksheet | 24 | 230 | 1152 | 235 |
| Score details worksheet, including its title | 24 | 479 | 1152 | 235 |
| Footnote | 24 | 718 | 1152 | 32 |

#### 3. Place the title and make the three sliders work

1. Drag **Text** from Objects to the page. Type **Scorecard**, press Return, and type **FY2025 · 24 eligible insurers ranked on claims ratio fit, stability and growth**. Select the first line and make it **22 pt bold**. Set the subtitle to **11 pt regular**. Click **OK** and place this object using the first row of the placement table.
2. From the Sheets list drag **Score bars** onto the page. Position it using its row in the table. Click the sheet's **▼** menu and select **Fit → Entire View**. Untick **Title** on this dashboard sheet because you will add a separate heading beside the sector key.
3. With the chart still selected, open **▼ → Parameters → Weight ICR**. A control appears. If it already appeared when you added the chart, select the existing control. On the **control's own ▼** choose **Slider** if needed, tick **Floating**, and set the position from the **Weight ICR control** row. Choose **Edit Title** and type **Claims ratio fit**. This changes the label the reader sees. The parameter used by your formula is still called Weight ICR.
4. Repeat for **Weight Stability** and **Weight Growth**. Give them the display titles **Stability** and **Growth**, then place them in the middle and right positions. If the chart menu does not list a control, open the **Score bars worksheet**, Control-click that parameter in the Data pane → **Show Parameter**, then return to the dashboard.
5. Click each control in turn. Under **Layout → Background** choose white, then set **Inner Padding** to **8** on all sides. Make sure the current number and slider handle are both visible. The row should read **Claims ratio fit 40**, **Stability 30**, **Growth 30**.
6. Try dragging the growth handle one step to **35**. Its displayed number and at least some bar values should change. Set it back to **30**. A slider adjusts the scoring formula for every insurer. This dashboard needs no year or insurer dropdown.

#### 4. Style the ranked bars and sector key

1. Add a floating **Text** object for the **Bar chart heading**. Enter **Weighted score by insurer** in **15 pt bold**. On a second line add **Top eight of 24 at the selected weights** in **10 pt regular**. Set the object background to white. Set the chart beneath it to white as well.
2. On the **Score bars worksheet**, check that **Sector** is on **Color** and **AVG(Weighted Score)** is on **Label**. In the Label panel tick **Show mark labels**. Format Weighted Score as Number (Custom) with **1 decimal**. Set the horizontal axis to **0–100** and title it **Score out of 100**. Hover over a bar and check that its tooltip includes insurer name, sector, and the three component scores.
3. Match the sector colours used in **your Market Overview**, so Public, Private, and Standalone Health have the same meaning on both pages. If you used the preview palette, the RGB values are **74, 112, 150** for Public, **25, 121, 103** for Private, and **188, 105, 46** for Standalone Health. If a sector is absent from **Edit Colors** because the top eight exclude it, temporarily edit the Short Name filter's **Top** tab to **None**, assign all three colours, and then restore **Top 8 by Average of Weighted Score**.
4. Back on the dashboard, drag a floating **Text** object into the **Sector key** position. Type **■ Public     ■ Private     ■ Standalone Health** on one line. Select each square individually and give it the corresponding bar colour. Use **10 or 11 pt** text, right alignment, and a white background. This key stays the same as different sectors enter the top eight. If Tableau also added a separate Sector legend, use that legend's **▼ → Remove from Dashboard** to remove the duplicate.
5. If bars look crowded, check that the chart has only eight names and **Fit → Entire View** is selected. Adjust **Marks → Size** on the worksheet until there is a small gap between bars. If a label vanishes at 100, use **Label → Alignment** to place it just inside the end of the bar and check the contrast.

#### 5. Place a readable detail table under the bars

1. Drag **Score details** into its position from the placement table. From its **▼** choose **Fit → Fit Width**. Fit Width uses the available horizontal space and lets readers scroll vertically. Keep the worksheet title visible, double-click it, and enter **Score details** in **15 pt bold**.
2. On the **Score details worksheet**, shorten the displayed column headings. Control-click a measure heading in the table and choose **Edit Alias** if available. Keep the insurer name and live rank together on the left. Use **Premium (₹ cr)**, **3-yr ICR**, **ICR fit**, **ICR spread (pp)**, **Stability**, **5-yr adj. growth**, **Growth score**, and **Score** for the remaining headings. Here **pp** means percentage points, and **adj.** means merger-adjusted.
3. Set premium to whole crore with a thousands separator, ranks to whole numbers, and scores to one decimal. For **3-yr ICR** and **5-yr adj. growth**, use **Number (Custom)** with a **% suffix**. These fields already store values such as 81.2. On the dashboard, give the table a white background and **8 px** of inner padding.
4. At the top of the table, Tata AIG's row should show rank **1**, premium **2,285**, three-year ICR **81.2%**, ICR fit **100.0**, spread **7.0 pp**, stability **82.6**, adjusted growth **35.8%**, growth score **69.6**, and overall score **85.7**. If the table order stays fixed after a weight change, check the **Short Name** sort on this worksheet as well as on the bars.
5. Aim to see at least the first five rows immediately, as in the preview. Use **Format → Cell Size → Shorter** if you need slightly more room. Drag the boundary between column headings to widen a clipped field. Scroll inside the table to confirm the remaining insurers are accessible.
6. Add a final floating **Text** object at the footnote position, in **10 pt**. Enter **Growth uses merger-adjusted premium. Source: IRDAI Handbook 2024–25. Give at least one weight a positive value.** This explains why, for example, HDFC ERGO General's five-year growth is **7.8%** in this table and **39.2%** on the Deep-Dive page, which uses reported premium.

#### 6. Test the sliders, then save the default view

Move one slider at a time. The order below is **claims ratio fit / stability / growth**. Read the final settings on all three controls before comparing your results.

| Slider settings | What to check |
| --- | --- |
| 40 / 30 / 30 | Tata AIG **85.7**, Future Generali **84.3**, Zuno **83.0**. On **Score check**, all 24 differences from SQL round to zero. |
| 0 / 0 / 100 | **Magma HDI** moves to the first bar and first table row with **100**. The chart now shows the growth leaders. |
| 0 / 100 / 0 | **Reliance General** leads with **100**, and its sector colour agrees with the key. |
| 100 / 0 / 0 | Look in the **full table**. Eleven insurers score **100** and share rank **1**. The eight-bar chart can show only part of this tie. |
| 0 / 0 / 0 | Weighted scores and live ranks are blank. Moving any weight above zero restores them. |

**Save and check.** Reset to **40 / 30 / 30**, scroll the detail table to the top, and choose **File → Save**. Your third dashboard is ready when the chart updates its top eight, the complete table re-ranks all 24, and the default values agree with the SQL check.

## Lesson 5. Finish and share

### Add the preview’s navigation bar to all three pages

Look at the top edge of the [Scorecard preview](previews/03-scorecard.png). The dark strip contains **Health Insurer Scorecard** on the left and three page names on the right. The current page is bold with a short underline. The dashboard's own title sits *below* that strip. At the bottom, the preview has a source on the left and a fiscal-year note on the right. This section adds those finishing details to your existing **1200 × 760** dashboards.

#### 1. Make room above and below your charts

1. Choose **File → Save**. Start on the **Market Overview** dashboard tab. If the editor panels are hidden, press **Esc**.
2. Click the existing **Market Overview** title box, then open **Layout** on the left. A selected item has an outline. If several objects overlap, select the one you want in **Layout → Item hierarchy**. For a floating object, you can type its position and size. **X** measures from the left, **Y** from the top, **W** is width, and **H** is height. Press Return after each number.
3. Use the table below as your **final placement**. These coordinates replace the earlier lesson's body positions when you add the navigation. Keep the dashboard size at **1200 × 760**. Leave the top **44 px** for navigation and the bottom **34 px** for the footer. Move the existing objects into place before adding the header.
4. Complete one dashboard and test it before arranging the next. You can reuse the navigation buttons you already dragged onto Market Overview and Insurer Deep-Dive.

| Existing object | Dashboard | X | Y | W | H |
| --- | --- | ---: | ---: | ---: | ---: |
| Page title and subtitle | Market Overview and Insurer Deep-Dive | 24 | 50 | 810 | 62 |
| Financial year dropdown | Market Overview | 955 | 52 | 220 | 58 |
| Choose an insurer dropdown | Insurer Deep-Dive | 930 | 52 | 246 | 58 |
| Three number cards, left to right | Both | 24 / 414 / 804 | 116 | 372 each | 88 |
| Market trend or ICR history | Respective dashboard | 24 | 216 | 1152 | 240 |
| Sector share | Market Overview | 24 | 468 | 1152 | 248 |
| Sector legend inside that chart's heading area | Market Overview | 804 | 475 | 368 | 24 |
| Insurer premium history | Insurer Deep-Dive | 24 | 468 | 568 | 248 |
| Premium rank history | Insurer Deep-Dive | 608 | 468 | 568 | 248 |
| Page title and subtitle | Scorecard | 24 | 50 | 1152 | 62 |
| Three sliders, left to right | Scorecard | 24 / 414 / 804 | 116 | 372 each | 70 |
| Bar chart heading | Scorecard | 24 | 196 | 690 | 44 |
| Sector key beside the heading | Scorecard | 714 | 196 | 462 | 44 |
| Score bars | Scorecard | 24 | 240 | 1152 | 216 |
| Score details | Scorecard | 24 | 468 | 1152 | 210 |
| Existing growth and weights note | Scorecard | 24 | 682 | 1152 | 34 |

**Check before continuing.** There should be an empty strip above the page title. On Scorecard, use **Fit → Entire View** for the eight bars and **Fit → Fit Width** for the scrollable detail table. On the other pages, the filter should sit beside the subtitle and the three numbers should fit on one row.

#### 2. Build the header on Market Overview

The four boxes below touch edge to edge. Giving each the same background creates one continuous strip. There is no large background object to drag over your buttons.

| Header item | X | Y | W | H |
| --- | ---: | ---: | ---: | ---: |
| Project name: Health Insurer Scorecard | 0 | 0 | 730 | 44 |
| Market Overview | 730 | 0 | 165 | 44 |
| Insurer Deep-Dive | 895 | 0 | 180 | 44 |
| Scorecard | 1075 | 0 | 125 | 44 |

1. In the left **Dashboard** panel, under **Objects**, select **Floating**. Drag a **Text** object onto the dashboard. Enter **Health Insurer Scorecard**, select the text, and choose **13 pt bold**, white, left aligned. Click **OK**.
2. Select that text object and enter **X 0, Y 0, W 730, H 44** in **Layout**. Set its **Background** to **RGB 25, 47, 54** (dark blue-grey). Set **Outer Padding** to **0**. For **Inner Padding**, untick **All sides equal**, then use **24 px left** and about **9 px top**. The project name should line up with the page title below it.
3. For **Market Overview**, the current page, drag in another **Text** object. Type **Market Overview** in **11 pt bold**, white, centred. Give it the Market Overview coordinates in the header table, the same dark background, zero outer padding and about 10 px top inner padding. This is a location marker. The other two items are buttons.
4. Select the existing **Insurer Deep-Dive** button, or drag **Navigation** from Objects if the button is missing. Click the button once, then use its upper-right **▼ → Edit Button**. Set **Navigate to** to **Insurer Deep-Dive** and **Button Style** to **Text Button** (or **Text**). Enter **Insurer Deep-Dive** in **Title**. In the same dialog, look directly below Title for **Font**. Click the dropdown showing the current font name, often **Tableau Bold**. In the picker choose size **11** and the **white** text colour. Set **Border** to **None** and **Background** to **RGB 25, 47, 54**. Click **OK**. Set its **Layout** to **X 895, Y 0, W 180, H 44**, with zero outer padding and no border.
5. Repeat for the **Scorecard** button. Set **both** its destination and its title to **Scorecard**. Use **X 1075, Y 0, W 125, H 44**. If you see a narrow white seam, check that both adjoining objects have zero outer padding and the same background.
6. Add the active-page underline. Drag a floating **Blank** object onto the page. In **Layout**, set its **Background** to **RGB 140, 215, 194**, set inner and outer padding to zero, then enter **X 758, Y 40, W 109, H 4**. It should sit across the bottom of the Market Overview label. If it disappears behind the label, select the Blank object in **Item hierarchy** and use **Floating Order → Bring to Front** from its menu.

#### 3. Repeat the header on Insurer Deep-Dive and Scorecard

Keep the **three page names in the same slots on every dashboard**. Only the current-page marker and its underline change. Use the header table above for each object's X, Y, W and H.

| Dashboard you are editing | Market Overview slot | Insurer Deep-Dive slot | Scorecard slot | Active underline X, Y, W, H |
| --- | --- | --- | --- | --- |
| Market Overview | Bold Text | Navigate to Insurer Deep-Dive | Navigate to Scorecard | 758, 40, 109, 4 |
| Insurer Deep-Dive | Navigate to Market Overview | Bold Text | Navigate to Scorecard | 916, 40, 138, 4 |
| Scorecard | Navigate to Market Overview | Navigate to Insurer Deep-Dive | Bold Text | 1091, 40, 93, 4 |

1. Open **Insurer Deep-Dive**. Position the project-name Text box on the left, then set up the three slots according to the second row. If your second button is still blank, double-click it and set **Navigate to → Scorecard** as well as its title. Add the underline under **Insurer Deep-Dive**.
2. Open **Scorecard**. Use the last row: two Navigation buttons on the right side of the strip followed by a bold **Scorecard** Text label and its underline. Your three sliders should still be fully visible below the page title.
3. If a click selects a button while editing, that is expected. On Mac, **Option-click** a Navigation button to try its destination in authoring mode. In Presentation Mode, use an ordinary click. [Tableau's guide to Navigation objects](https://help.tableau.com/current/pro/desktop/en-us/dashboards_create.htm)

#### 4. Finish the footer and check all six links

1. On **each** dashboard add two floating **Text** objects. Set the font to **9 pt**, use the dashboard background or transparent shading, and set outer padding to zero. Place the **source** at **X 24, Y 726, W 710, H 28**, left aligned. Enter **Source: IRDAI Handbook on Indian Insurance Statistics 2024–25**. Place the **year note** at **X 744, Y 726, W 432, H 28**, right aligned. Enter **FY labels show the year ending in March.**
2. On **Scorecard**, edit the existing note above the footer so the source appears once. Use **Growth uses merger-adjusted premium. Give at least one weight a positive value.** The preview's “Design preview” label describes the mock-up and can be omitted from the finished workbook.
3. Click **Presentation Mode** on the toolbar. Starting at Market Overview, click this route. It exercises every destination button once:

   **Market Overview → Insurer Deep-Dive → Scorecard → Market Overview → Scorecard → Insurer Deep-Dive → Market Overview.**
4. After each click, check that the page title matches the bold, underlined tab. On Market Overview, change the year once. On Insurer Deep-Dive, change the insurer. On Scorecard, move the growth slider and scroll the table. If a control cannot be clicked, check its coordinates against the body table and check for a floating object covering it.
5. Press **Esc**. Restore **FY2025**, **Tata AIG**, and **40 / 30 / 30** on their respective pages. Return to **Market Overview** and choose **File → Save**.

### Save the file for someone else's computer

1. Set Market Overview to **FY2025**, Insurer Deep-Dive to **Tata AIG**, and Scorecard to **40/30/30**. Click **Market Overview** to make it the opening page.
2. Choose **File → Save As**. Choose the **tableau** folder inside your project. In the file-type or format dropdown select **Tableau Packaged Workbook (.twbx)** if offered. Save with the filename **health_insurer_scorecard.twbx**. The packaged version includes copies of the local data used by the charts. [Tableau's packaged workbook instructions](https://help.tableau.com/current/pro/desktop/en-us/save_savework_packagedworkbooks.htm)
3. In Finder open **Downloads → scorecard → tableau**. Select the saved file and press **Command + I** if you need to check its full filename under **Name & Extension**. Reopen the packaged workbook. Choose FY2016 and try the growth-only weights once more. Restore the defaults, select Market Overview, and save.

### Give a GitHub visitor a preview and a live link

1. In Finder, inside the **tableau** folder, press **Command + Shift + N** to create a folder. Name it **screenshots**.
2. Open **Market Overview** in Presentation Mode. Press **Command + Shift + 4**, then drag a rectangle around the complete dashboard. Release to take the screenshot. Find the screenshot in your Mac's screenshot location (usually Desktop), rename it **market-overview.png**, and move it into **screenshots**. Repeat for the other pages with **insurer-deep-dive.png** and **scorecard.png**.
3. For the live version, open the workbook in Tableau Public. Choose **Server → Tableau Public → Save to Tableau Public**. Sign in to your Tableau Public account, name the workbook **Indian Health Insurer Scorecard**, and click **Save**. Publishing makes the workbook and its data publicly accessible. [Tableau Public publishing instructions](https://help.tableau.com/current/pro/desktop/en-us/publish_workbooks_tableaupublic.htm)
4. When the published page opens, go to Market Overview, click **Share**, and copy the link. Paste it into a private browser window to confirm someone else can open the dashboards and use the controls.
5. The [project README](../README.md) links to the published dashboard, packaged workbook and all three screenshots. If you publish your own copy, update the live dashboard link there and replace the images in [screenshots](screenshots/).

**Finished result.** A visitor can read your finding, see a preview on GitHub, open the live dashboard, and download the workbook to explore the calculations.

## Optional claims chart

The three required pages are complete without this exercise. If you want to explore claims settlement, the third CSV covers standalone health insurers and includes a different set of companies and years.

1. Make a blank worksheet called **Claims settlement**. Choose **Data → New Data Source → Text file**, open [claims_status.csv](reference_exports/claims_status.csv), return to the sheet, and select the new source in the Data pane.
2. Drag **Short Name** to Filters and select **Aditya Birla Health**. From the filter pill menu choose **Show Filter**. On its control choose **Single Value (dropdown)**.
3. Drag **Fy Label** to Columns and **Paid Within 3m Pct** to Rows. Set that pill to **Measure → Average**, and choose **Line** on Marks. The line shows the percentage of paid claims that were paid within three months.
4. Drag **Repudiation Pct** onto Tooltip and set it to **Average**. Format both percentage fields with Number (Custom), 1 decimal and a % suffix. Hover over FY2021 and expect **99.7%** paid within three months and **10.7%** repudiated among paid plus repudiated claims.
5. If you place this sheet on Insurer Deep-Dive, add its own Short Name filter from its dashboard sheet menu. Rename the control **Claims panel insurer**. Double-click the chart title and use **Insert** to include the selected Short Name filter value in the title. This keeps its company selection clear alongside the other charts.

## If something looks wrong

| What you see | How to fix it |
| --- | --- |
| I see a data grid but no Columns, Rows, or Marks. | Click a worksheet tab at the bottom. The grid is the Data Source screen. |
| I can't find a field. | Click **Data** beside Analytics, clear the field search, and check the source at the top of the left pane. Annual charts use [insurer_year_wide.csv](reference_exports/insurer_year_wide.csv). Ranking sheets use [scorecard.csv](reference_exports/scorecard.csv). On a blank sheet you can click the source before adding fields. |
| My premium is a count, or the numeric column has an Abc icon. | In the Data pane Control-click the field → **Change Data Type → Number (decimal)**. If necessary choose **Convert to Measure** too. Remove the old pill from the shelf and drag the field back. Open its menu → **Measure → Sum** for premium. |
| Tableau treats an insurer ID or year key as an amount. | Control-click **Insurer Id** or **Year Key** in the Data pane → **Change Data Type → Number (whole)**, then **Convert to Dimension** if offered. IDs and year keys identify records. Use **Fy Label** when the exercise asks for a year on Columns or Filters. |
| A value that should be 87.0% appears as 8,700%. | Control-click the ICR field in the Data pane → **Default Properties → Number Format → Number (Custom)**. Use one decimal and type % in Suffix. For **Market Share**, use the Percentage format because it stores fractions. |
| A card keeps showing its old label after I duplicate it. | On Marks, click **Text → …**. Remove the stale value token and use **Insert** to add the new measure. Double-click the sheet title separately to edit the heading. |
| Choosing a year leaves one bar in the trend chart. | On the market year filter open **Apply to Worksheets → Selected Worksheets**. Tick only the three Market number cards. If an old filter remains on a trend sheet, open that sheet and remove Fy Label from its Filters shelf. |
| Choosing one insurer changes the whole market. | On the company dropdown choose **Apply to Worksheets → Selected Worksheets**. Tick only the six deep-dive sheets. On ICR history, use **Industry ICR %** for the benchmark and keep Short Name outside context. |
| Several growth numbers or the latest-year card for an old insurer are blank. | Select Tata AIG to test your setup. SQL leaves growth blank where there is too little comparable history. A company with no FY2025 record has no latest-year figure. |
| I see only one line on ICR history. | Check that the Measure Values card contains all three fields, the Measure Names filter allows all three, **Measure Names** is on **Color**, and Marks is **Line**. |
| The sliders change but the bars stay in the original order. | Use **Weighted Score** for bar length and as the descending sort field on **Short Name**. **Total Score** is the fixed SQL result. Use **Rank (live)** for the table and compute it by **Short Name**. |
