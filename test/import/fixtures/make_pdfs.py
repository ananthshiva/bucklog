# Makes the PDF fixtures: statements laid out like PhonePe's and Google Pay's,
# with made-up payments. Run from this folder: python3 make_pdfs.py (needs reportlab).
from reportlab.lib.pagesizes import A4
from reportlab.pdfgen import canvas
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.lib.pdfencrypt import StandardEncryption
pdfmetrics.registerFont(TTFont('Sans','/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf'))

def phonepe(path, enc=None):
    c = canvas.Canvas(path, pagesize=A4, encrypt=enc)
    c.setFont('Sans', 12); c.drawString(40, 800, 'Transaction Statement for 98XXXXXX10')
    c.setFont('Sans', 9); c.drawString(40, 785, 'Dec 01, 2026 - Dec 06, 2026')
    y = 750
    for x, h in [(40,'Date'),(150,'Transaction Details'),(420,'Type'),(490,'Amount')]: c.drawString(x, y, h)
    rows = [('Dec 06, 2026','10:15 pm','Paid to SWIGGY LIMITED','T2612062215123456789','633412345678','Paid by','XXXXXX1234','DEBIT','₹249'),
            ('Dec 05, 2026','08:02 am','Received from Asha Rao','T2612050802123456789','633412345600','Credited to','XXXXXX1234','CREDIT','₹500'),
            ('Dec 04, 2026','07:30 pm','Paid to Ravi Kumar','T2612041930123456789','633412345601','Paid by','XXXXXX1234','DEBIT','₹1,200.50')]
    for d,t,desc,tid,utr,pb,acct,typ,amt in rows:
        y -= 30
        c.setFont('Sans', 9); c.drawString(40, y, d); c.drawString(150, y, desc); c.drawString(420, y, typ); c.drawString(490, y, amt)
        c.setFont('Sans', 7)
        c.drawString(40, y-11, t); c.drawString(150, y-11, 'Transaction ID'); c.drawString(215, y-11, tid)
        c.drawString(150, y-21, 'UTR No.'); c.drawString(215, y-21, utr)
        c.drawString(150, y-31, pb); c.drawString(215, y-31, acct)
        y -= 20
    c.setFont('Sans', 7); c.drawString(40, 60, 'Page 1 of 1'); c.drawString(40, 48, 'This is a system generated statement. For any queries, contact PhonePe support.')
    c.save()

def gpay(path):
    c = canvas.Canvas(path, pagesize=A4)
    c.setFont('Sans', 14); c.drawString(40, 800, 'Google Pay')
    c.setFont('Sans', 9); c.drawString(40, 780, 'Transaction statement period 01 December 2026 - 06 December 2026')
    y = 740
    for x,h in [(40,'Date & time'),(160,'Transaction details'),(480,'Amount')]: c.drawString(x,y,h)
    for d,t,desc,tid,by,amt in [('06 Dec, 2026','02:05 PM','Paid to Sharma Store','633499999999','HDFC Bank 1234','₹340'),
                              ('05 Dec, 2026','09:00 AM','Received from Asha Rao','633499999998','HDFC Bank 1234','₹100')]:
        y -= 40
        c.setFont('Sans', 9); c.drawString(40,y,d); c.drawString(160,y,desc); c.drawString(480,y,amt)
        c.setFont('Sans', 7); c.drawString(40,y-11,t); c.drawString(160,y-11,'UPI Transaction ID: '+tid); c.drawString(160,y-21,'Paid by '+by)
    c.save()

phonepe('phonepe.pdf')
phonepe('phonepe-locked.pdf', StandardEncryption('9876', canPrint=1))
gpay('gpay.pdf')
