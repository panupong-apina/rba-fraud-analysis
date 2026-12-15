# rba-fraud-analysis
Account takeover detection on 33M login records using SQL (PostgreSQL): detection rules, rule evaluation, and query optimization.


## Overview

Account takeover happens when someone other than the owner logs in to an
account, usually with stolen or guessed credentials. This project looks for
those logins in the RBA dataset, a synthesized record of more than 33 million
login attempts by 3.3 million users of a single sign-on service.

The work is done in SQL on PostgreSQL. It covers loading and cleaning the
data, writing detection rules, measuring how well each rule separates
account takeovers from normal logins, and tuning the slower queries. Selected
alerts are written up as case investigations.


## Dataset

The [Login Data Set for Risk-Based Authentication](https://zenodo.org/records/6782156)
(Wiefling et al., 2022) was synthesized from logins to a Norwegian single
sign-on service between February 2020 and February 2021. It is published
under CC BY 4.0.

Each row is one login attempt, with the user ID, timestamp, IP address,
location, device and browser details, and whether the login succeeded. Two
flags mark the rows of interest: `is_attack_ip` for IP addresses found in a
known attacker dataset, and `is_account_takeover` for logins that the
service's incident response team identified as account takeovers.

The data is not stored in this repository. See [data/README.md](data/README.md)
for download steps, the full data dictionary, and known limitations.
