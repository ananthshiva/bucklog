# Makes paytm-long.pdf: a 245-page statement laid out like Paytm's PDF, with
# made-up payments. Rows carry day and month only; the year is in each
# page's header. Run from this folder: python3 make_paytm_pdf.py (reportlab).
from reportlab.lib.pagesizes import A4
from reportlab.pdfgen import canvas
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
pdfmetrics.registerFont(TTFont('Sans', '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf'))
MON = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec']
c = canvas.Canvas('paytm-long.pdf', pagesize=A4)
n = 0
for page in range(245):
    c.setFont('Sans', 11); c.drawString(30, 810, "Paytm Statement for 1 JAN'26 - 31 DEC'26")
    c.setFont('Sans', 8)
    for x, h in [(30, 'Date & Time'), (110, 'Transaction Details'), (330, 'Notes & Tags'), (410, 'Your Account'), (500, 'Amount')]:
        c.drawString(x, 780, h)
    y = 760
    for r in range(6):
        day, month = 28 - (n // 6) % 28, 12 - (n // 168) % 12
        hour = [8, 10, 11, 12, 15, 21][r]
        t = '%d:%02d %s' % (hour - 12 if hour > 12 else hour, (n * 7) % 60, 'PM' if hour >= 12 else 'AM')
        credit = n % 5 == 0
        c.setFont('Sans', 8)
        c.drawString(30, y, '%d %s' % (day, MON[month - 1])); c.drawString(30, y - 10, t)
        c.drawString(110, y, ('Received from Friend %d' if credit else 'Paid to Shop %d') % n)
        c.setFont('Sans', 6.5)
        if not credit: c.drawString(110, y - 10, 'UPI ID: shop%d@ybl on HDFC Bank' % n)
        c.drawString(110, y - 19, 'UPI Ref No: %d' % (600000000000 + n))
        c.drawString(330, y, '' if credit else '#Food')
        c.drawString(410, y, 'HDFC Bank - 34')
        c.setFont('Sans', 8)
        c.drawString(500, y, ('+ Rs.%d' % (100 + n)) if credit else ('- Rs.%d.50' % (10 + n)))
        y -= 120
        n += 1
    c.setFont('Sans', 6); c.drawString(30, 30, 'Page %d of 245' % (page + 1))
    c.showPage()
c.save()
