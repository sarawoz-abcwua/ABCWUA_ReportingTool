# Fabric notebook source

# METADATA ********************

# META {
# META   "kernel_info": {
# META     "name": "synapse_pyspark"
# META   }
# META }

# MARKDOWN ********************

# # Switch imported dataflows to ABCWUA's sources
# Run this in the **ABCWUA** workspace after importing Hazen's dataflows. It replaces only the five queries that read Hazen's Excel copies with ABCWUA's SQL Server and Oracle queries.
# 
# 1. Leave `DRY_RUN = True` and **Run all** to see what would change.
# 2. Set `DRY_RUN = False` and **Run all** again to save the changes.
# 3. Open the three dataflows, choose the SQL Server and Oracle connections, save, and preview before running.

# CELL ********************

DRY_RUN = True   # set to False to save the changes

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# CELL ********************

# ABCWUA source queries, keyed by dataflow and by the query name Hazen uses
SOURCES = {
  'ASRVDS': {
    'Data_ASR_AF_xlsx': r'''let
  Source = Sql.Database("sql19cluster", "OPSABCWTP", [Query = "Select  DATESTAMP  Date,#(lf)case#(lf)      when CAST(VARID AS varchar) = 91118 then 'VDSW1ITOT'#(lf)      when CAST(VARID AS varchar) = 91237 then 'ASRW1ETOT'#(lf)      when CAST(VARID AS varchar) = 91117 then 'ASRW1ITOT'#(lf)      when CAST(VARID AS varchar) = 90697 then 'ADOPSTOT'#(lf)      else CAST(VARID AS varchar)#(lf)      end#(lf)AS TagID,#(lf)CAST(CURVALUE AS INT) / 325.851 --CONVERT TO ACRE FT FROM KG#(lf)as 'Acre-Feet/Day'#(lf)from DATATBL#(lf)where VARID in (91118, 91237, 91117, 90697)#(lf)and DATESTAMP>= DATEADD(#(lf)   MONTH, DATEDIFF(MONTH, 0,GETDATE())-12,0)#(lf)      order by TagID, Date desc"])
in
  Source''',
    'Data_ASR_KG_xlsx': r'''let
  Source = Sql.Database("sql19cluster", "OPSABCWTP", [Query = "select#(lf)case#(lf)       when CAST(VARID AS varchar) = 91344 then 'VDSW1ITOT'#(lf)       when CAST(VARID AS varchar) = 91343 then 'ASRW1ETOT'#(lf)       when CAST(VARID AS varchar) = 91341 then 'ASRW1ITOT'#(lf)       when CAST(VARID AS varchar) = 91345 then 'ADOPSTOT'#(lf)          end#(lf)AS TagID,#(lf)DATESTAMP Date,#(lf)CURVALUE as Final_Daily_Reading#(lf)from DATATBL#(lf)where VARID in (91343, 91341, 91344, 91345)#(lf)and DATESTAMP>= DATEADD(#(lf)    MONTH, DATEDIFF(MONTH, 0,GETDATE())-12,0)#(lf)       order by TagID, Date desc"])
in
  Source''',
  },
  'MAS_NWSA': {
    'CCB_Sandia_Excel': r'''let
  Source = Oracle.Database("CCBPRD-DB-OCI.ABCWUA.ORG:1521/CCBPROD.CCBPRDDBSUB1.PRODUCTION.ORACLEVCN.COM", [Query = "select to_char(trunc(bseg.end_dt - 5, 'MONTH')+14, 'MM/DD/YYYY') as ""NOMINAL DATE"", calcln.BILL_SQ as ""SANDIA PEAK SERVICE QUANTITY"" from#(lf)cisadm.ci_bill bill inner join#(lf)cisadm.ci_bseg bseg on bill.bill_id = bseg.bill_id#(lf)inner join cisadm.ci_bseg_calc calc on calc.bseg_id = bseg.bseg_id#(lf)inner join cisadm.ci_bseg_calc_ln calcln on calcln.bseg_id = bseg.bseg_id#(lf)where bill.acct_id in ('5556579560')#(lf)and trunc(bseg.end_dt - 5, 'MONTH') > add_months(trunc(sysdate, 'MONTH'), -13)#(lf)and bseg.bseg_stat_flg = '50'#(lf)and calcln.descr_on_bill like 'Commodity Charge%'#(lf)order by trunc(bseg.end_dt - 5, 'MONTH')", HierarchicalNavigation = true])
in
  Source''',
    'CCB_Tierra_Excel': r'''let
  Source = Oracle.Database("CCBPRD-DB-OCI.ABCWUA.ORG:1521/CCBPROD.CCBPRDDBSUB1.PRODUCTION.ORACLEVCN.COM", [Query = "select to_char(trunc(bseg.end_dt - 5, 'MONTH')+14, 'MM/DD/YYYY') as ""NOMINAL DATE"", calcln.BILL_SQ as ""TIERRA WEST SERVICE QUANTITY"" from#(lf)cisadm.ci_bill bill inner join#(lf)cisadm.ci_bseg bseg on bill.bill_id = bseg.bill_id#(lf)inner join cisadm.ci_bseg_calc calc on calc.bseg_id = bseg.bseg_id#(lf)inner join cisadm.ci_bseg_calc_ln calcln on calcln.bseg_id = bseg.bseg_id#(lf)where bill.acct_id in ('9066579560')#(lf)and trunc(bseg.end_dt - 5, 'MONTH') > add_months(trunc(sysdate, 'MONTH'), -13)#(lf)and bseg.bseg_stat_flg = '50'#(lf)and calcln.descr_on_bill like 'Commodity Charge%'#(lf)order by trunc(bseg.end_dt - 5, 'MONTH')", HierarchicalNavigation = true])
in
  Source''',
  },
  'Totalizers': {
    'Totalizers_Source_xlsx': r'''let
  Source = Sql.Database("sql19cluster", "OPSABCWTP", [Query = "SELECT *#(lf)FROM (#(lf)    SELECT readings.datestamp AS RecordDate, #(lf)           tagid.name, #(lf)           readings.VARID, #(lf)           readings.CURVALUE AS 'KGs/Day',#(lf)           ROW_NUMBER() OVER (PARTITION BY tagid.name, CAST(readings.DATESTAMP AS DATE) ORDER BY readings.datestamp ASC) AS rn#(lf)    FROM VARDESC AS tagid#(lf)    JOIN DATADDF AS readings ON tagid.VARID = readings.VARID#(lf)    WHERE tagid.NAME IN ('ATRWP1TOT','ATRWP2TOT','ATRWP3TOT','ATRWP4TOT','BURWP1TOT','BURWP2TOT','BURWP3TOT','BURWP4TOT','BURWP5TOT','CHWWP1TOT','CHWWP2TOT','CHWWP3TOT','CHWWP4TOT','CHWWP5TOT',#(lf)  'COLWP1TOT','COLWP2TOT','CORWP1TOT','CORWP2TOT','DURWP1TOT','DURWP2TOT','DURWP3TOT','DURWP5TOT','DURWP6TOT','DURWP7TOT','EUBWP1TOT','EUBWP3TOT','EUBWP4TOT','EUBWP6TOT',#(lf)  'EUBWP7TOT','EUBWP8TOT','GONWP1TOT','GONWP2TOT','GONWP3TOT','GRIWP1TOT','GRIWP3TOT','GRIWP4TOT','LDRWP1TOT','LDRWP2TOT','LDRWP3TOT','LDRWP4TOT','LEAWP1TOT','LEAWP2TOT',#(lf)  'LEAWP3TOT','LOMWP1TOT','LOMWP5TOT','LOMWP6TOT','PONWP2TOT','RIDWP1TOT','RIDWP2TOT','RIDWP3TOT','RIDWP4TOT','RIDWP5TOT','SBAWP1TOT','THSWP1TOT','THSWP4TOT','THSWP5TOT',#(lf)  'THSWP6TOT','THSWP7TOT','THSWP8TOT','VCLWP1TOT','VCLWP2TOT','VCLWP3TOT','VLAWP1TOT','VLAWP2TOT','VLAWP3TOT','VLAWP4TOT','VLAWP5TOT','VLAWP6TOT','WAWWP1TOT','WAWWP2TOT',#(lf)  'WKRWP1TOT','WKRWP2TOT','WKRWP3TOT','WKRWP4TOT','YALWP1TOT','YALWP2TOT','YALWP3TOT','ZAMWP1TOT','ZAMWP2TOT','BCIWP1TOT','MDCWP1TOT','CRLWP1TOT','CRLWP2TOT','CRLWP3TOT',#(lf)  'CRLWP4TOT','CRLWP5TOT','CRLWP7TOT','CRLWP8TOT','CRLWP9TOT','ALAPSTOT','DFEFQIT_E02_KG','DFWFQIT_W02_KG','SWRPPS_NTOT_KG','SWRPPS_STOT_KG','ADOPSTOT') #(lf)    AND CAST(readings.DATESTAMP AS DATE) IN (#(lf)        '"&Date.ToText(Datestamp_Start)&"',#(lf)        '"&Date.ToText(Datestamp_End)&"'#(lf)    )#(lf)) ranked#(lf)WHERE rn = 1#(lf)ORDER BY RecordDate, name;", EnableCrossDatabaseFolding = true]),
  #"Replaced value" = Table.ReplaceValue(Source, "EUBWP1TOT", "LOVWP1TOT", Replacer.ReplaceText, {"name"}),
  #"Replaced value 1" = Table.ReplaceValue(#"Replaced value", "EUBWP3TOT", "LOVWP3TOT", Replacer.ReplaceText, {"name"}),
  #"Replaced value 2" = Table.ReplaceValue(#"Replaced value 1", "EUBWP4TOT", "LOVWP4TOT", Replacer.ReplaceText, {"name"}),
  #"Replaced value 3" = Table.ReplaceValue(#"Replaced value 2", "EUBWP6TOT", "LOVWP6TOT", Replacer.ReplaceText, {"name"}),
  #"Replaced value 4" = Table.ReplaceValue(#"Replaced value 3", "EUBWP7TOT", "LOVWP7TOT", Replacer.ReplaceText, {"name"}),
  #"Replaced value 5" = Table.ReplaceValue(#"Replaced value 4", "EUBWP8TOT", "LOVWP8TOT", Replacer.ReplaceText, {"name"}),
  #"Replaced value 6" = Table.ReplaceValue(#"Replaced value 5", "ADOPSTOT", "ADO Overflow TOT", Replacer.ReplaceText, {"name"})
in
  #"Replaced value 6"''',
  },
}

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# CELL ********************

import base64, json, re, time
import requests
import notebookutils

API = "https://api.fabric.microsoft.com/v1"
workspace_id = notebookutils.runtime.context["currentWorkspaceId"]
headers = {"Authorization": "Bearer " + notebookutils.credentials.getToken("pbi")}

def call(method, url, **kwargs):
    r = requests.request(method, url, headers=headers, **kwargs)
    if r.status_code == 202:  # long-running operation
        location = r.headers["Location"]
        while True:
            time.sleep(3)
            status = requests.get(location, headers=headers).json()
            if status["status"] not in ("NotStarted", "Running"):
                break
        if status["status"] != "Succeeded":
            raise RuntimeError(json.dumps(status))
        r = requests.get(location + "/result", headers=headers)
        if r.status_code >= 400:  # updates have no result body
            return {}
    r.raise_for_status()
    return r.json() if r.content else {}

def mashup_part(definition):
    return next(p for p in definition["parts"] if p["path"] == "mashup.pq")

def decode(part):
    return base64.b64decode(part["payload"]).decode("utf-8-sig")

def swap(mashup, queries):
    text, missing = mashup.replace("\r\n", "\n"), []
    for name, body in queries.items():
        pattern = r"(?ms)^shared " + re.escape(name) + r" = .*?;(?=\n(?:\[[^\n]*\]\n)?shared |\s*\Z)"
        new = "shared " + name + " = " + body + ";"
        text, count = re.subn(pattern, lambda m: new, text, count=1)
        if not count:
            missing.append(name)
    if "\r\n" in mashup:
        text = text.replace("\n", "\r\n")
    return text, missing

dataflows = call("GET", f"{API}/workspaces/{workspace_id}/dataflows")["value"]
originals = {}  # kept so a change can be undone in this session

for suffix, queries in SOURCES.items():
    found = [d for d in dataflows if re.search(r"Ingest_" + suffix + r"(_copy\d+)?$", d["displayName"])]
    if len(found) != 1:
        print(f"SKIPPED {suffix}: expected one CI/CD dataflow, found {len(found)}")
        continue
    name = found[0]["displayName"]
    url = f"{API}/workspaces/{workspace_id}/dataflows/{found[0]['id']}"
    definition = call("POST", url + "/getDefinition")["definition"]
    part = mashup_part(definition)
    old = decode(part)
    new, missing = swap(old, queries)
    if missing:
        print(f"SKIPPED {name}: query not found: {', '.join(missing)}")
        continue
    originals[name] = old
    print(f"{name}: {', '.join(queries)}")
    if new == old:
        print("  already uses ABCWUA sources")
        continue
    if DRY_RUN:
        print("  dry run, nothing saved")
        continue
    part["payload"] = base64.b64encode(new.encode("utf-8")).decode()
    call("POST", url + "/updateDefinition", json={"definition": definition})
    saved = decode(mashup_part(call("POST", url + "/getDefinition")["definition"]))
    ok = saved.replace("\r\n", "\n").rstrip() == new.replace("\r\n", "\n").rstrip()
    print("  updated and verified" if ok else "  WARNING: saved text differs, check it in Fabric")

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }
