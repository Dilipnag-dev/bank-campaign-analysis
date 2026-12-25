# DAX measures

All measures are **already inside** the Power BI project. This page is for reading and interview revision.

## Core

**Customers Contacted**: Customers contacted in a campaign

```dax
Customers Contacted =
COUNTROWS ( Contact )
```

**Sign-ups**: Customers who opened a term deposit

```dax
Sign-ups =
SUM ( Contact[Subscribed] )
```

**Success Rate**: Share of contacted customers who signed up

```dax
Success Rate =
DIVIDE ( [Sign-ups], [Customers Contacted] )
```

**Calls Made**: Total calls, counting every repeat call

```dax
Calls Made =
SUM ( Contact[Calls This Campaign] )
```

**Sign-ups per 100 Calls**: Efficiency of the calling effort

```dax
Sign-ups per 100 Calls =
DIVIDE ( [Sign-ups], [Calls Made] ) * 100
```

**Avg Calls per Customer**: Average calls made to each customer

```dax
Avg Calls per Customer =
DIVIDE ( [Calls Made], [Customers Contacted] )
```

## Call strategy

**Customers Over 3 Calls %**: Customers who were called more than 3 times

```dax
Customers Over 3 Calls % =
DIVIDE ( CALCULATE ( [Customers Contacted], Contact[Calls This Campaign] > 3 ), [Customers Contacted] )
```

**Sign-ups Kept %**: Share of sign-ups that would still happen if calling stopped at the limit

```dax
Sign-ups Kept % =
VAR CallLimit = SELECTEDVALUE ( 'Call Limit'[Call Limit] )
RETURN DIVIDE ( CALCULATE ( [Sign-ups], Contact[Calls This Campaign] <= CallLimit ), [Sign-ups] )
```

**Calls Saved %**: Share of calls that would not be made with the limit

```dax
Calls Saved % =
VAR CallLimit = SELECTEDVALUE ( 'Call Limit'[Call Limit] )
RETURN DIVIDE ( SUMX ( Contact, MAX ( Contact[Calls This Campaign] - CallLimit, 0 ) ), [Calls Made] )
```

## Segments

**Past Responder Success**: Success rate among customers who said yes to an earlier campaign

```dax
Past Responder Success =
CALCULATE ( [Success Rate], 'Previous Outcome'[Previous Outcome] = "Said yes before" )
```

**New Customer Success**: Success rate among customers never contacted before

```dax
New Customer Success =
CALCULATE ( [Success Rate], 'Previous Outcome'[Previous Outcome] = "New customer" )
```

**Share of Contacts**: Each age band as a share of all contacts

```dax
Share of Contacts =
DIVIDE ( [Customers Contacted], CALCULATE ( [Customers Contacted], ALLSELECTED ( Profile[Age Band] ) ) )
```

**Avg Euribor 3M**: Average 3-month Euribor interest rate (%), economic context

```dax
Avg Euribor 3M =
AVERAGE ( Month[Euribor 3M] )
```

## Titles

**Title Calls**: Chart title that updates with the slicers

```dax
Title Calls =
"Success falls from " & FORMAT ( CALCULATE ( [Success Rate], Contact[Calls Band] = "1" ), "0%" ) & " on the first call to " & FORMAT ( CALCULATE ( [Success Rate], Contact[Calls Band] = "10+" ), "0%" ) & " after 10+ calls"
```

**Title Call Limit**: Chart title that updates with the slicers

```dax
Title Call Limit =
VAR Kept = CALCULATE ( [Sign-ups Kept %], 'Call Limit'[Call Limit] = 3 )
VAR Saved = CALCULATE ( [Calls Saved %], 'Call Limit'[Call Limit] = 3 )
RETURN "Stopping at 3 calls keeps " & FORMAT ( Kept, "0%" ) & " of sign-ups and saves " & FORMAT ( Saved, "0%" ) & " of calls"
```

**Title Previous**: Chart title that updates with the slicers

```dax
Title Previous =
"Customers who said yes before: " & FORMAT ( [Past Responder Success], "0%" ) & " say yes again, vs " & FORMAT ( [New Customer Success], "0%" ) & " of new customers"
```

**Title Channel**: Chart title that updates with the slicers

```dax
Title Channel =
"Mobile calls succeed " & FORMAT ( CALCULATE ( [Success Rate], Channel[Channel] = "Mobile" ), "0%" ) & " of the time, landlines " & FORMAT ( CALCULATE ( [Success Rate], Channel[Channel] = "Landline" ), "0%" )
```

**Title Age**: Chart title that updates with the slicers

```dax
Title Age =
"Ages 65+ say yes " & FORMAT ( CALCULATE ( [Success Rate], Profile[Age Band] = "65+" ), "0%" ) & ", ages 30-49 only " & FORMAT ( CALCULATE ( [Success Rate], Profile[Age Band] IN { "30-34", "35-39", "40-44", "45-49" } ), "0%" )
```

**Title Contacts by Age**: Chart title that updates with the slicers

```dax
Title Contacts by Age =
"...yet ages 30-49 received " & FORMAT ( CALCULATE ( [Share of Contacts], Profile[Age Band] IN { "30-34", "35-39", "40-44", "45-49" } ), "0%" ) & " of all calls"
```

**Title Success by Year**: Chart title that updates with the slicers

```dax
Title Success by Year =
"Success rate rose from " & FORMAT ( CALCULATE ( [Success Rate], Month[Year] = 2008 ), "0%" ) & " in 2008 to " & FORMAT ( CALCULATE ( [Success Rate], Month[Year] = 2010 ), "0%" ) & " in 2010"
```

