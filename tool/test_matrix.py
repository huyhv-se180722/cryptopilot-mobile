"""T-154 (D-165): the test case matrix of an evidence folder, as .xlsx.

    python tool/test_matrix.py test-evidence/<date>_<commit>

Reads 03_tests.json (every automated test of the run), summary.json (the
gates), 05_e2e/summary.json when the end-to-end suites ran, the test sources
(ids cited in names and file headers) and the known accessibility gaps, and
writes 06_test-matrix.xlsx with the sheets Summary, Requirements, Automated
tests, System test cases (filled in by the tester on a device) and Findings.
Needs openpyxl only; a local tool, not run on the CI.
"""

import json
import re
import sys
from collections import defaultdict
from pathlib import Path

from openpyxl import Workbook
from openpyxl.comments import Comment
from openpyxl.formatting.rule import CellIsRule
from openpyxl.styles import Alignment, Border, Font, PatternFill, Side
from openpyxl.utils import get_column_letter
from openpyxl.worksheet.datavalidation import DataValidation

# Mobile scope (mobile CLAUDE.md "Sources"; SRS 3.1.1, D-142, D-143). Names and
# descriptions copied from the SRS in D:\CAP (Report 3, table of screens).
REQUIREMENTS = [
    ("SCR-04", "Authentication", "Log In", "Login form with email, password and Remember me.", "/login"),
    ("SCR-05", "Authentication", "Forgot Password", "Form to request a password reset link by email.", "/forgot-password"),
    ("SCR-06", "Authentication", "Reset Password", "Form to set a new password from a valid reset link.", "/reset-password"),
    ("SCR-07", "Account", "Profile & Settings", "Profile, notification preferences, theme; other settings open the web.", "/account"),
    ("SCR-08", "Market Data", "Trader Dashboard", "Watchlist snapshot, active plans and open positions, news.", "/home"),
    ("SCR-09", "Market Data", "Market List", "Spot and Futures pairs with price, 24h change, volume.", "/markets"),
    ("SCR-10", "Market Analysis", "Spot Pair Analysis", "Candlestick chart, timeframes, indicators, setup score.", "/analysis/spot/:symbol"),
    ("SCR-11", "Market Analysis", "Futures Pair Analysis", "Spot analysis plus mark/index price, funding rate and countdown.", "/analysis/futures/:symbol"),
    ("SCR-12", "Watchlist & Alerts", "Watchlist", "Watched pairs grouped by label with price, change and setup score.", "/markets (Watchlist)"),
    ("SCR-13", "Watchlist & Alerts", "Alert List", "Alerts with type, condition, status, trigger count.", "/alerts"),
    ("SCR-14", "Watchlist & Alerts", "Create/Edit Alert", "Price or indicator condition, trigger mode, expiry.", "/alerts (sheet)"),
    ("SCR-15", "Notification", "Notification Center", "Notifications with unread status and navigation.", "/notifications"),
    ("SCR-16", "Trading Plan", "Trading Plan List", "Plans by status (read-only on mobile, A-61).", "/plans"),
    ("SCR-18", "Trading Plan", "Trading Plan Detail", "Plan inputs, calculation snapshot, warnings, live position.", "/plan/:id"),
    ("SCR-19", "Trading Plan", "Close Position", "Confirmation of closing a simulated position.", "/plan/:id (sheet)"),
    ("SCR-20", "Journal & Performance", "Trading Journal", "Simulated and manual trades with filters and results.", "/plans (Journal)"),
    ("SCR-21", "Journal & Performance", "Journal Entry Detail", "Trade facts and editable review fields.", "/journal/:id"),
    ("SCR-24", "Community", "Community Feed", "Latest, Most liked, Saved, My posts; coin and market filters.", "/community"),
    ("SCR-25", "Community", "Post Detail", "Post content, reactions, bookmarks, threaded comments.", "/community/:postId"),
    ("SCR-26", "Community", "Create/Edit Post", "Title, content, coin tags, market type, images.", "/community/new"),
    ("SCR-27", "Community", "Report Post", "Reason and description of a violation.", "/community/:postId (sheet)"),
    ("SCR-29", "AI Assistant", "AI Assistant", "Conversations, chat and context selector.", "/ai"),
    ("PT-SPOT", "Paper trading (D-142)", "Spot demo trading", "Virtual funds: Buy/Sell, limit/market, OCO/OTO, open orders, TR-26 warnings.", "/trade (Spot)"),
    ("PT-FUT", "Paper trading (D-142)", "Futures demo trading", "Leverage, margin type, positions, TP/SL, calculator, funding.", "/trade (Futures)"),
    ("PT-ASSETS", "Paper trading (D-142)", "Assets and history", "Wallets, transfers, PnL, equity, order and fill history.", "/assets"),
    ("ACADEMY", "Academy (D-143)", "Academy", "Lessons, beginner path, glossary, progress.", "/academy"),
]

# Test files whose subject is one requirement, when the tests do not cite it.
FILE_REQUIREMENTS = [
    (r"app_flows|auth_view_models|session_controller|auth_interceptor|router_redirect", ["SCR-04", "SCR-05", "SCR-06"]),
    (r"account", ["SCR-07"]),
    (r"home", ["SCR-08"]),
    (r"market|coin_|watchlist", ["SCR-09"]),
    (r"watchlist", ["SCR-12"]),
    (r"analysis|chart|candle", ["SCR-10", "SCR-11"]),
    (r"alerts", ["SCR-13", "SCR-14"]),
    (r"notification", ["SCR-15"]),
    (r"plans_|plan_journal|plan_detail", ["SCR-16", "SCR-18"]),
    (r"journal", ["SCR-20", "SCR-21"]),
    (r"community|composer|member", ["SCR-24", "SCR-25", "SCR-26"]),
    (r"ai_", ["SCR-29"]),
    (r"paper|trade_|spot_|order_book", ["PT-SPOT"]),
    (r"futures", ["PT-FUT"]),
    (r"assets|history", ["PT-ASSETS"]),
    (r"academy|lesson", ["ACADEMY"]),
]

# Main flows to run by hand on a device (system test). Steps follow the SRS
# use cases; the tester fills Result, Evidence, Tester and Date.
SYSTEM_CASES = [
    ("SCR-04", "Sign in with a valid Trader account", "Backend up; verified Trader", "1. Open the app. 2. Enter email and password. 3. Tap Sign in.", "Home (SCR-08) opens; no error."),
    ("SCR-04", "Wrong password shows MSG03", "Verified Trader", "1. Enter a wrong password. 2. Tap Sign in.", "MSG03 under the form; still on SCR-04."),
    ("SCR-04", "Empty fields show MSG01", "-", "1. Leave both fields empty. 2. Tap Sign in.", "MSG01 under each field; no request sent."),
    ("SCR-05", "Request a reset link", "Signed out", "1. Tap Forgot password. 2. Enter the email. 3. Send.", "Neutral success message (no account enumeration)."),
    ("SCR-04", "Remember me keeps the session", "Signed in with Remember me", "1. Close the app. 2. Reopen it.", "Home opens without signing in again."),
    ("SCR-08", "Home shows watchlist, plans, positions and news", "Signed in; data on the account", "1. Open Home.", "All sections load; MSG42 disclaimer shown."),
    ("SCR-09", "Markets list updates prices live", "Backend realtime up", "1. Open Markets > Spot. 2. Watch a row for 10 s.", "Price changes with up green / down red and a sign; status Live."),
    ("SCR-09", "Offline shows Delayed, then Live again", "Signed in", "1. Turn on airplane mode 30 s. 2. Turn it off.", "Delayed banner, then Live; no missing candle (T-138)."),
    ("SCR-10", "Spot analysis with timeframe and indicators", "Signed in", "1. Open BTCUSDT analysis. 2. Switch to 4h. 3. Add RSI.", "Chart redraws; score card and indicator values shown."),
    ("SCR-11", "Futures analysis shows funding countdown", "Signed in", "1. Open BTCUSDT Futures analysis.", "Mark/index price, funding rate and a running countdown."),
    ("SCR-12", "Add and remove a pair from the watchlist", "Signed in", "1. Open a pair sheet. 2. Tap Watch. 3. Remove it.", "Row appears, then is removed; MSG26 asked when it has alerts."),
    ("SCR-14", "Create a price alert", "Signed in", "1. Alerts > +. 2. BTCUSDT, Cross above, price. 3. Save.", "Alert ACTIVE in the list; MSG14 or MSG27 at the plan limit."),
    ("SCR-13", "Pause, resume and delete an alert", "An alert exists", "1. Pause. 2. Resume. 3. Swipe to delete and confirm.", "Status follows each action; deleted after confirmation."),
    ("SCR-15", "Open a notification", "An unread notification", "1. Open Notifications. 2. Tap the item.", "Marked read; the referenced screen opens."),
    ("SCR-16", "Plan list tabs", "Plans on the account", "1. Open Plans. 2. Switch Open positions / Active / History.", "Each tab lists its plans; create and edit open the web (A-61)."),
    ("SCR-18", "Plan detail and close position", "An executed plan", "1. Open the plan. 2. Close position. 3. Confirm.", "SCR-19 estimate shown; position closed; journal entry created."),
    ("SCR-21", "Edit a journal review", "A journal entry", "1. Open the entry. 2. Edit lessons learned. 3. Save.", "Saved; facts of a simulated trade stay read-only."),
    ("PT-SPOT", "Spot market buy with virtual funds", "Demo account opened", "1. Trade > Spot. 2. Buy BTC by total. 3. Confirm.", "'Demo · virtual funds' shown; fill in history; wallet updated."),
    ("PT-SPOT", "Limit order and cancel", "Demo account", "1. Place a limit buy under the price. 2. Cancel it.", "Order in Open orders, then cancelled; funds released."),
    ("PT-SPOT", "TR-26 blocking warning stops the order", "Demo account", "1. Enter a quantity above the balance.", "Blocking warning in the form; Buy disabled."),
    ("PT-FUT", "Open and close a Futures long", "Demo account with Futures funds", "1. Trade > Futures. 2. Long at market. 3. Close 100 %.", "Position card with leverage, uPnL %, TP/SL; closed for (exit - entry) x size."),
    ("PT-ASSETS", "Transfer between Spot and Futures", "Demo account", "1. Assets > Transfer. 2. 100 USDT Spot to Futures.", "Both wallets change by 100; transfer in history."),
    ("SCR-24", "Read the community feed and like a post", "Posts exist", "1. Open Community. 2. Like a post.", "Like count +1; tab filters work."),
    ("SCR-26", "Create a post", "Signed in", "1. Community > New. 2. Title, content, coin tag. 3. Publish.", "Post in My posts; MSG shown for an empty title."),
    ("SCR-29", "Ask the AI assistant with a pair context", "AI configured on the backend", "1. Open AI. 2. Select BTCUSDT. 3. Ask a question.", "Answer with disclaimer; MSG29 at the quota."),
    ("ACADEMY", "Read a lesson and mark it done", "Lessons exist", "1. Academy > a lesson. 2. Mark as done.", "Progress updated; Vietnamese labels inside the Academy only."),
    ("SCR-07", "Change the theme and notification preferences", "Signed in", "1. Account > Dark theme. 2. Turn off email notifications.", "Theme changes at once; preference saved."),
    ("NFR", "Dates and chart axes stay English with a vi-VN device", "Device language Vietnamese", "1. Open a chart and the history.", "Month names and axes in English (A-43)."),
    ("NFR", "360 dp phone, light and dark", "Emulator 360 x 800", "1. Visit each tab in light and dark.", "No overflow, readable text, nothing cut off."),
]

ID = re.compile(r"\b(SCR-\d+|BR-?\d+|MSG\d{2}|UC-?\d+|TR-\d+|A-\d+|D-\d+)\b")

FONT = "Arial"
HEAD = PatternFill("solid", start_color="1F3A5F")
SOFT = PatternFill("solid", start_color="F2F4F7")
INPUT = PatternFill("solid", start_color="FFF2CC")
THIN = Side(style="thin", color="D0D5DD")
BOX = Border(left=THIN, right=THIN, top=THIN, bottom=THIN)


def norm(i):
    return re.sub(r"^(BR|UC)(\d)", r"\1-\2", i)


def file_ids(path):
    """Ids cited in the comment block at the top of a test file."""
    try:
        text = Path(path).read_text(encoding="utf-8")
    except OSError:
        return set()
    head = []
    for line in text.splitlines():
        if line.startswith("//"):
            head.append(line)
        elif line.strip():
            break
    return {norm(m) for m in ID.findall("\n".join(head))}


def level_of(path, widget_files):
    if path.startswith("test/contract/"):
        return "Contract (API)"
    if path.startswith("test/a11y/"):
        return "Accessibility"
    if path.startswith("test/tool/"):
        return "Tooling"
    return "Widget" if path in widget_files else "Unit"


def read_tests(evidence, root):
    suites, tests, results = {}, {}, []
    for line in (evidence / "03_tests.json").read_text(encoding="utf-8").splitlines():
        if not line.startswith("{"):
            continue
        e = json.loads(line)
        t = e.get("type")
        if t == "suite":
            p = e["suite"]["path"].replace("\\", "/")
            suites[e["suite"]["id"]] = p[p.rfind("/test/") + 1 :] if "/test/" in p else p
        elif t == "testStart":
            tests[e["test"]["id"]] = (e["test"], e["time"])
        elif t == "testDone" and e["testID"] in tests:
            test, start = tests[e["testID"]]
            if e.get("hidden") and e["result"] == "success":
                continue
            outcome = "SKIP" if e.get("skipped") else ("PASS" if e["result"] == "success" else "FAIL")
            results.append((suites.get(test["suiteID"], "?"), test["name"], outcome, (e["time"] - start) / 1000))
    widget_files = set()
    for path in {r[0] for r in results}:
        f = root / path
        if f.exists() and "testWidgets(" in f.read_text(encoding="utf-8"):
            widget_files.add(path)
    return results, widget_files


def known_a11y(root):
    f = root / "test/a11y/a11y_guidelines_test.dart"
    if not f.exists():
        return []
    text = f.read_text(encoding="utf-8")
    block = text[text.find("_known = {") : text.find("};", text.find("_known = {"))]
    return re.findall(r"'([^']+ · [^']+ · [^']+)':\s*'((?:[^'\\]|\\.)*)'", block)


def style_header(ws, row, widths):
    for col, width in enumerate(widths, start=1):
        c = ws.cell(row=row, column=col)
        c.font = Font(name=FONT, bold=True, color="FFFFFF")
        c.fill = HEAD
        c.alignment = Alignment(vertical="center", wrap_text=True)
        c.border = BOX
        ws.column_dimensions[get_column_letter(col)].width = width
    ws.freeze_panes = ws.cell(row=row + 1, column=1)


def body(ws, first, last, cols, wrap=True):
    for r in range(first, last + 1):
        for c in range(1, cols + 1):
            cell = ws.cell(row=r, column=c)
            cell.font = Font(name=FONT, size=10)
            cell.alignment = Alignment(vertical="top", wrap_text=wrap)
            cell.border = BOX


def result_colours(ws, ref):
    ws.conditional_formatting.add(ref, CellIsRule(operator="equal", formula=['"PASS"'], font=Font(name=FONT, color="1A7F37", bold=True)))
    ws.conditional_formatting.add(ref, CellIsRule(operator="equal", formula=['"FAIL"'], font=Font(name=FONT, color="CF222E", bold=True)))


def main():
    evidence = Path(sys.argv[1] if len(sys.argv) > 1 else "")
    if not (evidence / "03_tests.json").exists():
        sys.exit("usage: python tool/test_matrix.py test-evidence/<date>_<commit>")
    root = Path(__file__).resolve().parent.parent
    summary = json.loads((evidence / "summary.json").read_text(encoding="utf-8"))
    e2e_file = evidence / "05_e2e" / "summary.json"
    e2e = json.loads(e2e_file.read_text(encoding="utf-8")) if e2e_file.exists() else None
    results, widget_files = read_tests(evidence, root)
    header_ids = {p: file_ids(root / p) for p in {r[0] for r in results}}
    env = summary["environment"]

    wb = Workbook()
    wb.calculation.fullCalcOnLoad = True

    # Automated tests.
    at = wb.active
    at.title = "Automated tests"
    heads = ["ID", "Level", "File", "Test", "Requirements", "Ids cited", "Result", "Time (s)"]
    at.append(heads)
    style_header(at, 1, [9, 15, 38, 70, 18, 26, 9, 9])
    by_req = defaultdict(int)
    for n, (path, name, outcome, secs) in enumerate(sorted(results), start=1):
        cited = {norm(m) for m in ID.findall(name)} | header_ids.get(path, set())
        reqs = {i for i in cited if i in {r[0] for r in REQUIREMENTS}}
        stem = Path(path).stem
        for pattern, ids in FILE_REQUIREMENTS:
            if re.search(pattern, stem):
                reqs.update(ids)
        for r in reqs:
            by_req[r] += 1
        at.append([f"AT-{n:04d}", level_of(path, widget_files), path, name, ", ".join(sorted(reqs)), ", ".join(sorted(cited - reqs)), outcome, round(secs, 2)])
    last_at = at.max_row
    body(at, 2, last_at, len(heads), wrap=False)
    at.auto_filter.ref = f"A1:H{last_at}"
    result_colours(at, f"G2:G{last_at}")

    # Requirements.
    rq = wb.create_sheet("Requirements", 0)
    heads = ["Requirement", "Module", "Name", "Description (SRS)", "Mobile route", "Automated tests", "Failed", "Automated result", "System test cases", "System passed", "Status"]
    rq.append(heads)
    style_header(rq, 1, [12, 20, 22, 46, 24, 11, 8, 11, 10, 10, 22])
    for i, (rid, module, name, desc, route) in enumerate(REQUIREMENTS, start=2):
        rq.append([
            rid, module, name, desc, route,
            f"=COUNTIF('Automated tests'!$E$2:$E${last_at},\"*\"&A{i}&\"*\")",
            f"=COUNTIFS('Automated tests'!$E$2:$E${last_at},\"*\"&A{i}&\"*\",'Automated tests'!$G$2:$G${last_at},\"FAIL\")",
            f'=IF(F{i}=0,"NONE",IF(G{i}>0,"FAIL","PASS"))',
            f"=COUNTIF('System test cases'!$B:$B,A{i})",
            f"=COUNTIFS('System test cases'!$B:$B,A{i},'System test cases'!$H:$H,\"Pass\")",
            f'=IF(H{i}="FAIL","Automated failure",IF(I{i}=0,"No system case",IF(J{i}=I{i},"Done","System test pending")))',
        ])
    last_rq = rq.max_row
    body(rq, 2, last_rq, len(heads))
    result_colours(rq, f"H2:H{last_rq}")
    rq["F1"].comment = Comment("Tests that cite the id, or whose file is about it (FILE_REQUIREMENTS in tool/test_matrix.py).", "T-154")

    # System test cases (filled by the tester).
    st = wb.create_sheet("System test cases", 2)
    st["A1"] = "Fill the yellow columns on a device (emulator cp_pixel or a phone) against the backend. Result: Pass, Fail, Blocked or Not run. Evidence: the screenshot file in 05_e2e/screenshots or your own. Row 3 is an example."
    st["A1"].font = Font(name=FONT, italic=True, color="5B6470")
    st.merge_cells("A1:K1")
    heads = ["ID", "Requirement", "Title", "Precondition", "Steps", "Expected result", "Actual result", "Result", "Evidence", "Tester", "Date"]
    for c, h in enumerate(heads, start=1):
        st.cell(row=2, column=c, value=h)
    style_header(st, 2, [8, 11, 30, 22, 40, 36, 26, 10, 26, 12, 11])
    st.append(["TC-000", "Example", "Sign in with a valid Trader account", "Backend up", "1. Open the app. 2. Sign in.", "Home opens.", "Home opened in 2 s.", "Pass", "screenshots/device_check_01_home.png", "QA", "2026-12-01"])
    for n, (rid, title, pre, steps, expected) in enumerate(SYSTEM_CASES, start=1):
        st.append([f"TC-{n:03d}", rid, title, pre, steps, expected, None, "Not run", None, None, None])
    last_st = st.max_row
    body(st, 3, last_st, len(heads))
    for r in range(3, 4):
        for c in range(1, len(heads) + 1):
            st.cell(row=r, column=c).font = Font(name=FONT, size=10, italic=True, color="8A8F98")
    for r in range(4, last_st + 1):
        for c in (7, 8, 9, 10, 11):
            st.cell(row=r, column=c).fill = INPUT
    dv = DataValidation(type="list", formula1='"Pass,Fail,Blocked,Not run"', allow_blank=True)
    st.add_data_validation(dv)
    dv.add(f"H4:H{last_st}")
    st.conditional_formatting.add(f"H4:H{last_st}", CellIsRule(operator="equal", formula=['"Pass"'], font=Font(name=FONT, color="1A7F37", bold=True)))
    st.conditional_formatting.add(f"H4:H{last_st}", CellIsRule(operator="equal", formula=['"Fail"'], font=Font(name=FONT, color="CF222E", bold=True)))

    # Findings.
    fd = wb.create_sheet("Findings")
    heads = ["ID", "Source", "Screen", "Theme", "Check", "Detail", "Severity", "Status", "Decision"]
    fd.append(heads)
    style_header(fd, 1, [8, 18, 24, 8, 26, 60, 10, 10, 30])
    for n, (key, reason) in enumerate(known_a11y(root), start=1):
        screen, theme, check = key.split(" · ")
        severity = "Medium" if "contrast" in check or "labelled" in check else "Low"
        fd.append([f"F-{n:03d}", "a11y_guidelines_test", screen, theme, check, reason.replace("\\'", "'"), severity, "Open", "Waits for the FE owner"])
    for g in summary["gates"]:
        if not g["passed"]:
            fd.append([f"F-{fd.max_row:03d}", "Gate", "-", "-", g["name"], g["detail"], "High", "Open", None])
    last_fd = max(fd.max_row, 2)
    body(fd, 2, last_fd, len(heads))

    # Summary.
    sm = wb.create_sheet("Summary", 0)
    sm.column_dimensions["A"].width = 44
    sm.column_dimensions["B"].width = 60
    sm["A1"] = "CryptoPilot mobile — test report"
    sm["A1"].font = Font(name=FONT, bold=True, size=16)
    rows = [
        ("Commit", env.get("Commit", "")),
        ("Branch", env.get("Branch", "")),
        ("Run", env.get("Started", "")),
        ("Runner", env.get("Runner", "")),
        ("Flutter", env.get("Flutter", "")),
        (None, None),
        ("Automated tests", f"=COUNTA('Automated tests'!A2:A{last_at})"),
        ("Passed", f"=COUNTIF('Automated tests'!G2:G{last_at},\"PASS\")"),
        ("Failed", f"=COUNTIF('Automated tests'!G2:G{last_at},\"FAIL\")"),
        ("Pass rate", f"=IF(B9=0,0,B10/B9)"),
        ("  Unit", f"=COUNTIF('Automated tests'!B2:B{last_at},\"Unit\")"),
        ("  Widget", f"=COUNTIF('Automated tests'!B2:B{last_at},\"Widget\")"),
        ("  Contract (API)", f"=COUNTIF('Automated tests'!B2:B{last_at},\"Contract (API)\")"),
        ("  Accessibility", f"=COUNTIF('Automated tests'!B2:B{last_at},\"Accessibility\")"),
        ("  Tooling", f"=COUNTIF('Automated tests'!B2:B{last_at},\"Tooling\")"),
        (None, None),
        ("Line coverage, hand-written code", summary["coverage"]["total"] / 100),
        ("Line coverage, data layer", summary["coverage"].get("data", 0) / 100),
        (None, None),
        ("Requirements in scope", f"=COUNTA(Requirements!A2:A{last_rq})"),
        ("  with automated tests", f"=COUNTIF(Requirements!F2:F{last_rq},\">0\")"),
        ("  automated result PASS", f"=COUNTIF(Requirements!H2:H{last_rq},\"PASS\")"),
        ("System test cases", f"=COUNTA('System test cases'!A4:A{last_st})"),
        ("  passed", f"=COUNTIF('System test cases'!H4:H{last_st},\"Pass\")"),
        ("  failed", f"=COUNTIF('System test cases'!H4:H{last_st},\"Fail\")"),
        ("  not run", f"=COUNTIF('System test cases'!H4:H{last_st},\"Not run\")"),
        ("Open findings", f"=COUNTIF(Findings!H2:H{last_fd},\"Open\")"),
        (None, None),
        ("End to end on a device", "; ".join(f"{s['name']}: {'PASS' if s['passed'] else 'FAIL'} ({s['checks'] - s['checksFailed']}/{s['checks']} checks)" for s in e2e["suites"]) if e2e else "Not run in this evidence folder (device check postponed by the owner)"),
        (None, None),
        ("Gates", None),
    ]
    rows += [(f"  {g['name']}", f"{'PASS' if g['passed'] else ('FAIL' if g['enforced'] else 'BELOW (reported)')} — {g['detail']}") for g in summary["gates"]]
    rows += [(None, None), ("Prepared by", None), ("Reviewed by", None), ("Date", None)]
    for i, (k, v) in enumerate(rows, start=3):
        if k is None:
            continue
        a, b = sm.cell(row=i, column=1, value=k), sm.cell(row=i, column=2, value=v)
        a.font = Font(name=FONT, bold=not k.startswith("  "))
        b.font = Font(name=FONT)
        b.alignment = Alignment(wrap_text=True, horizontal="left")
        if k in ("Pass rate", "Line coverage, hand-written code", "Line coverage, data layer"):
            b.number_format = "0.0%"
        if k in ("Prepared by", "Reviewed by", "Date"):
            b.fill = INPUT
        if k == "Gates":
            a.fill = SOFT
    sm["C19"] = "From 04_coverage/lcov.info of this run (tool/test_evidence.dart)."
    sm["C19"].font = Font(name=FONT, size=9, color="5B6470")

    out = evidence / "06_test-matrix.xlsx"
    wb.save(out)
    print(f"{out} — {len(results)} automated tests, {len(REQUIREMENTS)} requirements, {len(SYSTEM_CASES)} system cases")


if __name__ == "__main__":
    main()
