# Data

The dataset is not stored in this repository because of its size. This page explains where to get it, where to put it, and what each column means.

## Source

| | |
|---|---|
| Name | Login Data Set for Risk-Based Authentication (RBA dataset) |
| Authors | Stephan Wiefling, Paul René Jørgensen, Sigurd Thunem, Luigi Lo Iacono |
| Published | 30 June 2022, version 1.0.0 |
| Download | [Zenodo record 6782156](https://zenodo.org/records/6782156) (DOI: `10.5281/zenodo.6782156`) |
| Project page | [das-group/rba-dataset](https://github.com/das-group/rba-dataset) |
| License | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) |

The dataset holds more than 31.2 million login attempts from more than 3.3 million users of a large single sign-on service in Norway. It was synthesized from real login behaviour collected between February 2020 and February 2021.

## Download

1. Download `rba-dataset.zip` (1.1 GB) from the Zenodo record.
2. Check the file against the published MD5 checksum, `cc1b1078b3929650e6c08678caffcc57`.
3. Unzip it to any folder the PostgreSQL server can read, then set that path in `sql/02_load_logins.sql`.

PowerShell, using `C:\database\rba` as an example folder:

```powershell
curl.exe -L -o C:\database\rba\rba-dataset.zip "https://zenodo.org/records/6782156/files/rba-dataset.zip?download=1"
(Get-FileHash C:\database\rba\rba-dataset.zip -Algorithm MD5).Hash
Expand-Archive C:\database\rba\rba-dataset.zip -DestinationPath C:\database\rba\
```

The archive contains `rba-dataset.csv` (about 8.4 GB unzipped), along with the
authors' README, license, results notes, and images. Only the CSV file is used
in this project. Keep it outside the repository, or under `data/raw/`, which is
listed in `.gitignore`.

## Data dictionary

One row is one login attempt. Columns are listed in the order they appear in the CSV file. The last column is the name used in this project's SQL schema.

| CSV column | Type in file | Description | SQL column |
|---|---|---|---|
| index | Integer | Row number, starting at 0. Not described in the dataset documentation | `login_id` |
| Login Timestamp | Date-time string, for example `2020-02-03 12:43:30.772` | Time of the login attempt. No time zone is given | `login_ts` |
| User ID | Integer (64-bit, can be negative) | Pseudonymous ID of the account | `user_id` |
| Round-Trip Time [ms] | Integer, often empty | Latency between client and server, measured on the server | `rtt_ms` |
| IP Address | String | IP address of the login attempt | `ip_address` |
| Country | String | Country derived from the IP address, for example `NO` | `country` |
| Region | String | Region derived from the IP address. `-` when unknown | `region` |
| City | String | City derived from the IP address. `-` when unknown | `city` |
| ASN | Integer | Autonomous system number derived from the IP address | `asn` |
| User Agent String | String | User agent string sent by the client | `user_agent` |
| Browser Name and Version | String | Browser parsed from the user agent | `browser_name_version` |
| OS Name and Version | String | Operating system parsed from the user agent | `os_name_version` |
| Device Type | String | `mobile`, `desktop`, `tablet`, `bot`, or `unknown` | `device_type` |
| Login Successful | Boolean (`True` / `False`) | Whether the login succeeded | `login_successful` |
| Is Attack IP | Boolean (`True` / `False`) | Whether the IP address appears in a known attacker dataset | `is_attack_ip` |
| Is Account Takeover | Boolean (`True` / `False`) | Whether the service's incident response team identified the attempt as an account takeover | `is_account_takeover` |

During loading, `-` in `region` and `city` is converted to NULL, and `index` becomes the primary key `login_id`. See `sql/02_load_logins.sql`.

## Known limitations

- **The values are synthetic.** IP addresses, user agents, timestamps, and round-trip times were randomly generated. The authors warn against using the dataset in production systems.
- **Geography below country level is not reliable.** Region and city were derived from the generated IP addresses and do not reflect the relations in the original data.
- **Some network values do not exist in the real world.** These are ASNs of 500000 or higher, and IP addresses in `10.0.0.0/8`.
- **Device type is empty in 1,526 rows.** The original user agent strings could not be parsed.
- **Account takeover is a rare label.** Rule evaluation in this project reports counts alongside rates for that reason.

## Citation

> Stephan Wiefling, Paul René Jørgensen, Sigurd Thunem, and Luigi Lo Iacono. "Pump Up Password Security! Evaluating and Enhancing Risk-Based Authentication on a Real-World Large-Scale Online Service." ACM Transactions on Privacy and Security (2022). doi: [10.1145/3546069](https://doi.org/10.1145/3546069)

