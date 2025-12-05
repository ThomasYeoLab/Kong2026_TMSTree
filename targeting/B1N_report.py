from reportlab.platypus import SimpleDocTemplate, Paragraph, Image, Spacer, PageBreak, Table, TableStyle
from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
from reportlab.lib.pagesizes import A4
from reportlab.lib.units import inch
from PIL import Image as PILImage  # for getting image size
from datetime import datetime
from reportlab.lib.utils import ImageReader
from reportlab.lib import colors
import os
import glob
import argparse
from functools import partial


###########################################
###### Extract experiment variables
###########################################
# Obtain environment variables for B1N_CODE_DIR, B1N_OUT_DIR:
B1N_CODE_DIR = os.environ.get("B1N_CODE_DIR")
B1N_OUT_DIR = os.environ.get("B1N_OUT_DIR")
B1N_LIB_DIR = os.environ.get("B1N_LIB_DIR")

# for my own debug purpose. if not set, use default
if not B1N_CODE_DIR:
    B1N_CODE_DIR = "/home/rkong/storage/ruby/data/B1N_scripts/2024_B1N_scripts"
if not B1N_OUT_DIR:
    B1N_OUT_DIR = "/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_SPARK"
if not B1N_LIB_DIR:
    B1N_LIB_DIR = "/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects"
print("B1N_CODE_DIR:", B1N_CODE_DIR)
print("B1N_OUT_DIR:", B1N_OUT_DIR)
print("B1N_LIB_DIR:", B1N_LIB_DIR)
REPORT_DATA_DIR = os.path.join(B1N_LIB_DIR, "lib_data","report_data")
RESULTS_DIR = None
REPORT_DIR = None

# Function to load and scale images
def load_image(image_path, doc, max_width=None):
    img = Image(image_path)
    img.hAlign = 'CENTER'
    if max_width is None:
        max_width = A4[0] - doc.leftMargin - doc.rightMargin
    if img.drawWidth > max_width:
        scale = max_width / img.drawWidth
        img.drawWidth *= scale
        img.drawHeight *= scale
    return img

def draw_header(canvas, doc, license_number):
    #license_number="SR-R-xxxxx"
    # Margins
    margin_x = 0.5 * inch
    margin_y = A4[1] - 0.5 * inch  # A4[1] is the page height

    # Read image size
    logo_path = os.path.join(REPORT_DATA_DIR, "logo.png")
    # Open and convert image to RGB (preserves transparent background as white)
    pil_img = PILImage.open(logo_path).convert("RGBA")
    background = PILImage.new("RGBA", pil_img.size, (255, 255, 255, 0))
    pil_img = PILImage.alpha_composite(background, pil_img)
    pil_img = pil_img.convert("RGB")  # ReportLab can't handle RGBA directly

    img_reader = ImageReader(pil_img)

    # Resize proportionally
    img_width, img_height = pil_img.size
    max_w = 1.5 * inch
    max_h = 1.0 * inch
    scale = min(max_w / img_width, max_h / img_height)

    draw_w = img_width * scale
    draw_h = img_height * scale

    # Draw the image using ImageReader
    canvas.drawImage(img_reader, margin_x, margin_y - draw_h + 0.2 * inch, width=draw_w, height=draw_h, mask='auto')
    # Add slogan text below the logo align to the left, italic and bold
    slogan_text = "Enabling precision brain stimulation through neurotargeting"
    canvas.setFont("Helvetica-BoldOblique", 8)
    canvas.setFillGray(0.1)
    canvas.drawString(margin_x, margin_y - draw_h, slogan_text)

    # Draw QR code on  the top right corner and website below it
    qr_code_path = os.path.join(REPORT_DATA_DIR, "qr_code.png")
    website_address = "https://b1neuro.com"
    qr_code_img = PILImage.open(qr_code_path)
    qr_img_reader = ImageReader(qr_code_img)
    qr_code_img_width, qr_code_img_height = qr_code_img.size
    qr_max_w = 0.6 * inch
    qr_max_h = 0.6 * inch
    qr_scale = min(qr_max_w / qr_code_img_width, qr_max_h / qr_code_img_height)
    qr_draw_w = qr_code_img_width * qr_scale
    qr_draw_h = qr_code_img_height * qr_scale
    canvas.drawImage(qr_img_reader, A4[0] - margin_x - qr_draw_w, margin_y - qr_draw_h + 0.4*inch, width=qr_draw_w, height=qr_draw_h, mask='auto')
    canvas.setFont("Helvetica-Bold", 8)
    # draw the website address below the QR code and align it to the right
    canvas.drawRightString(A4[0] - margin_x, margin_y - draw_h , website_address)

    # Draw a black line below the header
    canvas.setStrokeColor(colors.black)
    canvas.setLineWidth(1)
    canvas.line(margin_x, margin_y - draw_h - 0.1 * inch, A4[0] - margin_x, margin_y - draw_h - 0.1 * inch)

    # Draw footer with page number
    canvas.setFont("Helvetica", 10)
    # License number has format like SG-R-XXXX
    # check if the 2nd character is R or not, if it's R it's for research purpose

    parts = license_number.split('-')
    if len(parts) > 1 and parts[1].upper() == 'R':
        footer_lefttext = "This report is intended for research purposes only."
    else:
        footer_lefttext = "This report is intended for medical reference only."
    # license number
    footer_righttext = f"License Number: {license_number}" 
    canvas.setFillGray(0.5)
    footer_y = 0.2 * inch
    canvas.drawString(margin_x, footer_y, footer_lefttext)
    canvas.drawRightString(A4[0] - margin_x, footer_y, footer_righttext)
    canvas.drawCentredString(A4[0] / 2, footer_y, f"Page {doc.page}")

def patient_info_table(patient_info, doc):
    # calculate age based on date of birth
    dob = datetime.strptime(patient_info.get("Date of Birth", ""), "%Y-%m-%d")
    today = datetime.today()
    age = today.year - dob.year - ((today.month, today.day) < (dob.month, dob.day))

    # Prepare data in two-column layout for table
    data = [
        ["Patient Name:", patient_info.get("Patient Name", ""), "Gender:", patient_info.get("Gender", "")],
        ["Age:", age, "Date of Birth:", patient_info.get("Date of Birth", "")],
        ["NRIC:", patient_info.get("NRIC", ""), "Report Date:", patient_info.get("Report Date", "")],
        ["Institution Name:", patient_info.get("Institution Name", ""), "Account Number:", patient_info.get("Account Number", "")],
    ]

    # Create table
    # obtain the width of the table
    usable_width = A4[0] - doc.leftMargin - doc.rightMargin
    col_widths = [usable_width * 0.2, usable_width * 0.3, usable_width * 0.2, usable_width * 0.3]

    table = Table(data, colWidths=col_widths)
    style = TableStyle([
        #("BOX", (0, 0), (-1, -1), 1, colors.black),
        ("INNERGRID", (0, 0), (-1, -1), 0.5, colors.grey),
        ("VALIGN", (0, 0), (-1, -1), "MIDDLE"),
        ("FONTNAME", (0, 0), (-1, -1), "Helvetica"),
        ("FONTSIZE", (0, 0), (-1, -1), 10),
    ])
    num_rows = len(data)
    for row in range(num_rows):
        style.add("BACKGROUND", (0, row), (0, row), colors.whitesmoke)
        style.add("BACKGROUND", (2, row), (2, row), colors.whitesmoke)
    
    table.setStyle(style)
    return table

def mri_info_table(mri_info, doc):
    # Prepare data in two-column layout for table
    # loop through mri_info and add to data
    data = []
    for key, value in mri_info.items():
        # Add to data in two-column layout
        data.append([key + ":", value])

    # Create table
    # obtain the width of the table
    usable_width = A4[0] - doc.leftMargin - doc.rightMargin
    col_widths = [usable_width * 0.4, usable_width * 0.6]

    table = Table(data, colWidths=col_widths)
    style = TableStyle([
        #("BOX", (0, 0), (-1, -1), 1, colors.black),
        ("INNERGRID", (0, 0), (-1, -1), 0.5, colors.grey),
        ("VALIGN", (0, 0), (-1, -1), "MIDDLE"),
        ("FONTNAME", (0, 0), (-1, -1), "Helvetica"),
        ("FONTSIZE", (0, 0), (-1, -1), 10),
    ])
    table.setStyle(style)
    return table

def section_title(title_text, doc):
    styles = getSampleStyleSheet()
    # bold the title
    title_text = "<b>" + title_text + "</b>"
    # set the title centered and customize font size
    title_style = ParagraphStyle(
        name="CenteredTitle",
        parent=styles["Normal"],
        alignment=1,  # Center
        fontSize=12,
        textColor=colors.black,
    )
    title = Paragraph(title_text, title_style)
    section_title_table = Table([[title]], colWidths=[A4[0] - doc.leftMargin - doc.rightMargin])
    # make it gray background and middle centered alignment
    section_title_table.setStyle(TableStyle([
        ("BACKGROUND", (0, 0), (-1, -1), colors.lightgrey),
        ("ALIGN", (0, 0), (-1, -1), "CENTER"),
        ("VALIGN", (0, 0), (-1, -1), "MIDDLE"),
        ("BOTTOMPADDING", (0, 0), (-1, -1), 4),
        ("TOPPADDING", (0, 0), (-1, -1), 2),
    ]))
    return section_title_table

def brain_network_image_1by4(Brainnetwork_img, Legend_img, doc, content):
    brain_img = load_image(Brainnetwork_img, doc)
    labels = [["Left Lateral", "Left Medial", "Right Lateral", "Right Medial"]]
    # Create a 1x4 Table
    table = Table(labels, colWidths=(A4[0] - doc.leftMargin - doc.rightMargin) / 4)  # Account for margins
    table.setStyle(TableStyle([
        ('ALIGN', (0, 0), (-1, -1), 'CENTER'),
        ('VALIGN', (0, 0), (-1, -1), 'MIDDLE'),
        ('TEXTCOLOR', (0, 0), (-1, -1), colors.black),
        ('FONTNAME', (0, 0), (-1, -1), 'Helvetica-Bold'),
        ('FONTSIZE', (0, 0), (-1, -1), 10),
    ]))
    legend_img = load_image(Legend_img, doc)
    content.append(brain_img)
    content.append(table)
    content.append(legend_img)
    return content

def brain_network_image(Brainnetwork_img, Networkpie_img, Legend_img, doc, content):
    # Load images
    brain_img = load_image(Brainnetwork_img, doc, 4.2*inch)
    pie_img = load_image(Networkpie_img, doc, 3.3*inch)
    legend_img = load_image(Legend_img, doc)

    # brain_img and network_pie_img are row 1, legend_img is row 2
    table_data = [
        [brain_img, pie_img],
        [legend_img, '']  # second cell is dummy
    ]
    # Create table and span legend across both columns
    
    img_table = Table(table_data, colWidths=([ 4.2*inch, 3.3*inch]))
    img_table.setStyle(TableStyle([
        ('SPAN', (0,1), (1,1)),               # Legend spans both columns
        ('VALIGN', (0,0), (-1,-1), 'MIDDLE'),
        ('ALIGN', (0,0), (-1,-1), 'CENTER'),
        ('BOTTOMPADDING', (0,0), (-1,-1), 10)
    ]))
    content.append(img_table)
    return content

def brain_best_target(BrainTargetBest_img, FC_img, Distance_img, doc, content):
    # Load images
    brain_img = load_image(BrainTargetBest_img, doc, 4.3*inch)
    fc_img = load_image(FC_img, doc, 1*inch)
    dist_img = load_image(Distance_img, doc, 1*inch)

    # brain_img and network_pie_img are row 1, legend_img is row 2
    table_data = [
        [brain_img, fc_img, dist_img]
    ]
    # Create table and span legend across both columns
    
    img_table = Table(table_data, colWidths=([ 4.3*inch, 1.6*inch, 1.6*inch]))
    img_table.setStyle(TableStyle([
        ('SPAN', (0,1), (1,1)),               # Legend spans both columns
        ('VALIGN', (0,0), (-1,-1), 'MIDDLE'),
        ('ALIGN', (0,0), (-1,-1), 'CENTER'),
        ('BOTTOMPADDING', (0,0), (-1,-1), 10)
    ]))
    content.append(img_table)
    return content

def note_frame(note_text, doc):
    styles = getSampleStyleSheet()
    note_text = note_text.replace('\n', '<br/>')
    # Create a frame for the note
    note_style = ParagraphStyle(
        name="Note",
        parent=styles["Normal"],
        fontSize=10,
        textColor=colors.black,
        alignment=0,
        leading=12,

        
    )
    # change spacing narrower
    note = Paragraph(note_text, note_style)
    
    # Create a table to hold the note
    note_table = Table([[note]], colWidths=[A4[0] - doc.leftMargin - doc.rightMargin])
    note_table.setStyle(TableStyle([
        ("BACKGROUND", (0, 0), (-1, -1), colors.whitesmoke),
        ("ALIGN", (0, 0), (-1, -1), "CENTER"),
        ("VALIGN", (0, 0), (-1, -1), "MIDDLE"),
        ("BOTTOMPADDING", (0, 0), (-1, -1), 4),
        ("TOPPADDING", (0, 0), (-1, -1), 2),
    ]))
    return note_table

def description_frame(description_text, doc):
    styles = getSampleStyleSheet()
    # description text was read from a file and contains line breaks
    # replace line breaks with <br/> for HTML rendering
    description_text = description_text.replace('\n', '<br/>')
    # Create a frame for the description
    description_style = ParagraphStyle(
        name="Description",
        parent=styles["Normal"],
        fontSize=12,
        textColor=colors.black,
        alignment=0,
        spaceAfter=0.2 * inch,
    )
    description = Paragraph(description_text, description_style)
    
    # Create a table to hold the description
    description_table = Table([[description]], colWidths=[A4[0] - doc.leftMargin - doc.rightMargin])
    description_table.setStyle(TableStyle([
        ("BACKGROUND", (0, 0), (-1, -1), colors.whitesmoke),
        ("ALIGN", (0, 0), (-1, -1), "CENTER"),
        ("VALIGN", (0, 0), (-1, -1), "MIDDLE"),
        ("BOTTOMPADDING", (0, 0), (-1, -1), 4),
        ("TOPPADDING", (0, 0), (-1, -1), 2),
    ]))
    return description_table

def get_coordinate_section(txt_file_path):
    styles = getSampleStyleSheet()
    elements = []
    m1_header = ["X", "Y", "Z"]
    fc_header = ["X", "Y", "Z", "Distance to scalp (mm)", "Distance to M1 (mm)", "RMT correction"]
    very_light_gray = colors.Color(red=0.95, green=0.95, blue=0.95)
    # Parse the content
    with open(txt_file_path, 'r', encoding='utf-8') as f:
        lines = [line.strip() for line in f if line.strip()]

    m1_data = []
    fc_data = []
    current_section = None

    for line in lines:
        if line.startswith("M1 coordinates"):
            current_section = 'm1'
            continue
        elif line.startswith("FC Target coordinates"):
            current_section = 'fc'
            continue
        elif '--' in line:
            continue
        elif line.startswith("x"):  # skip original headers
            continue

        row = line.split()
        if current_section == 'm1':
            m1_data.append(row)
        elif current_section == 'fc':
            fc_data.append(row)

    # M1 Table Section
    elements.append(Paragraph("M1 Coordinates:"))
    elements.append(Spacer(1, 6))

    m1_table = Table([m1_header] + m1_data, hAlign='LEFT')
    m1_table.setStyle(TableStyle([
        ('BACKGROUND', (0, 0), (-1, 0), very_light_gray),
        # First data row (row index 1)
        ('TEXTCOLOR', (0, 1), (-1, 1), colors.red),
        #('GRID', (0, 0), (-1, -1), 0.5, colors.black),
        ('ALIGN', (0, 0), (-1, -1), 'CENTER'),
    ]))

    elements.append(m1_table)
    elements.append(Spacer(1, 12))

    # FC Table Section
    elements.append(Paragraph("FC Target Coordinates:"))
    elements.append(Spacer(1, 6))

    fc_table = Table([fc_header] + fc_data, hAlign='LEFT')
    fc_table.setStyle(TableStyle([
        ('BACKGROUND', (0, 0), (-1, 0), very_light_gray),
        # First data row (row index 1)
        ('TEXTCOLOR', (0, 1), (-1, 1), colors.red),
        #('GRID', (0, 0), (-1, -1), 0.5, colors.black),
        ('ALIGN', (0, 0), (-1, -1), 'CENTER'),
    ]))

    elements.append(fc_table)
    elements.append(Spacer(1, 24))

    return elements


def build_B1N_report(patient_info, analysis_info):
    styles = getSampleStyleSheet()
    appendix_style = ParagraphStyle(
        name='AppendixHeading',
        parent=styles['Heading1'],
        fontSize=16,
        leftIndent=0,
        spaceAfter=12,
        spaceBefore=0,
        alignment=0  # 0 = left, 1 = center, 2 = right
    )

    ###########################################
    ###### Extract patient report images
    ###########################################
    ## For Patient
    # Brain network image
    Brainnetwork_img = os.path.join(REPORT_DIR, "BrainNetworks.png")
    Networkpie_img = os.path.join(REPORT_DIR, "NetworkPiechart.png")
    Legend_img = os.path.join(REPORT_DATA_DIR, "17BrainNetworkLegend.jpg")
    Description_brainnetwork_file = os.path.join(REPORT_DATA_DIR, "BrainNetworkDescription")

    Braintargetbest_img = os.path.join(REPORT_DIR, "BrainTargetsBest.png")
    FCpercentile_img = os.path.join(REPORT_DIR, "FCPercentile.png")
    Distpercentile_img = os.path.join(REPORT_DIR, "DistancePercentile.png")
    Description_target_file = os.path.join(REPORT_DATA_DIR, "TargetDescription.txt")

    ## For Clinician
    Coordinate_file = os.path.join(REPORT_DIR, analysis_info["subname"] + "_" + analysis_info["timepoint"] + "_MSHBM_target_coordinates_report.txt")
    Braintargetall_img = os.path.join(REPORT_DIR, "BrainTargets.png")
    M1_target_img = os.path.join(REPORT_DIR, "M1_MRIslices.png")
    Depression_target_img = os.path.join(REPORT_DIR, "Target_MRIslices.png")


    # Create the document
    now = datetime.now()
    date_string = now.strftime("%Y-%m-%d")
    doc = SimpleDocTemplate(os.path.join(REPORT_DIR, "B1N_report.pdf"), pagesize=A4)
    # set doc margins
    doc.leftMargin = 0.5 * inch
    doc.rightMargin = 0.5 * inch
    doc.topMargin = 1 * inch
    doc.bottomMargin = 0.5 * inch
    normal = styles["Normal"]
    # Set the font size and font name and line spacing for normal style
    normal.leading = 16
    normal.fontSize = 12
    normal.fontName = "Helvetica"
    title = styles["Title"]



    # Extract MRI information
    mri_info = {}
    #/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_SPARK/Preproc/PREPROC_REST/scripts/fmrinii/fmrinii_SPRK001_t0.txt
    fmrinii_file = os.path.join(B1N_OUT_DIR, analysis_info['groupname'], "Preproc", "PREPROC_REST",\
        "scripts", "fmrinii", f"fmrinii_{analysis_info['subname']}_{analysis_info['timepoint']}.txt")
    # check number of rows in the file, which is the number of scans
    with open(fmrinii_file, 'r') as f:
        lines = f.readlines()
    num_scans = len(lines)
    # check number of scans passed preprocessing
    # /mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_SPARK/Preproc/PREPROC_REST/SPRK002/SPRK002_t0/logs/SPRK002_t0.bold
    bold_file = os.path.join(B1N_OUT_DIR, analysis_info['groupname'], "Preproc", "PREPROC_REST",\
        analysis_info["subname"], analysis_info["subname"] + "_" + analysis_info["timepoint"],\
            "logs", f"{analysis_info['subname']}_{analysis_info['timepoint']}.bold")
    # check number of columns in the file, which is the number of scans
    with open(bold_file, 'r') as f:
        lines = f.readlines()
    num_scans_passed = len(lines[0].split())
    # add information to mri_info
    mri_info["Number of Preprocessed FMRI Scans"] = num_scans
    mri_info["Number of Survived FMRI Scans"] = num_scans_passed
    # find the number of outliers for each scan
    for i in range(num_scans):
        #/mnt/nas/CSC11/Yeolab/Data/CBIG_TMS_Projects/2024_SPARK/Preproc/PREPROC_REST/SPRK001/SPRK001_t0/qc/SPRK001_t0_bld001_*_motion_outliers.txt
        outlier_file = os.path.join(B1N_OUT_DIR, analysis_info['groupname'], "Preproc", "PREPROC_REST",\
            analysis_info["subname"], analysis_info["subname"] + "_" + analysis_info["timepoint"],\
                "qc", f"{analysis_info['subname']}_{analysis_info['timepoint']}_bld00{i+1}_*_motion_outliers.txt")
        # outlier_file contains a wildcard, so we need to find the actual file
        outlier_file = glob.glob(outlier_file)[0]
        
        print("outlier_file:", outlier_file)
        # check if the file exists
        if os.path.exists(outlier_file):
            # check the number of lines in the file
            with open(outlier_file, 'r') as f:
                lines = f.readlines()
            num_frames = len(lines)
            # it's a binarized file, so count the number of 1s
            num_outliers = sum(1 for line in lines if line.strip() == '0')
            # add to mri_info, num_outliers/num_frames 
            mri_info[f"Number of Outliers for FMRI Scan {i+1}"] = f"{num_outliers}/{num_frames}"


    # Read the description from the file including line breaks
    with open(Description_brainnetwork_file, 'r') as f:
        Description_brainnetwork = f.read()
    Description_brainnetwork = Description_brainnetwork.replace('\n', '<br/>')

    # Read the description from the file including line breaks
    with open(Description_target_file, 'r') as f:
        Description_target = f.read()
    Description_target = Description_target.replace('\n', '<br/>')

    # Patient information
    content = []
    table = patient_info_table(patient_info, doc)
    content.append(section_title("Patient Information", doc))
    content.append(table)
    content.append(Spacer(1, 0.4 * inch))

    # Coordinate information
    content.append(section_title("Coordinate Information", doc))
    coord_table = coordinate_section = get_coordinate_section(Coordinate_file)
    content.extend(coord_table)
    # Insert note
    note_text = ("<b>Target locations:</b>\n"
                "Target locations are reported by RAS xyz coordinates."
                " The optimal target locations is indicated by red color."
                " Alternative targets (black color) are provided in case the optimal target is not accessible."
                " In rare instances, no viable alternative targets may be identified.\n"
                "\n"
                "<b>Depth-corrected RMT</b>\n"
                "<i>Distance to scalp</i>:\n The distance from the FC target location to the brain's scalp surface\n"
                "\n"
                "<i>Distance to M1</i>\n The difference in scalp depth between the FC target and the M1 location, calculated as:"
                " (Distance from FC target to scalp) - (Distance from M1 to scalp)\n"
                "\n"
                "<i>RMT correction</i> \n The adjustment made to the RMT value based on <i>Distance to M1</i>.\n"
                "\n"
                " The depth-corrected dosage is the dosage adjusted for the distance from the scalp to the target.\n"
                " Examples:\n"
                " 1. RMT = 60%, RMT correction = \'2\', the corrected RMT should be 62%. Assuming 90% RMT dosage, final treatment dosage is 55.8%\n"
                " 2. RMT = 60%, RMT correction is \'-2\', the corrected RMT should be 58%. Assuming 90% RMT dosage, final treatment dosage is 52.2%\n"
    )
    content.append(note_frame(note_text, doc))

    # page break
    content.append(PageBreak())

    # Brain network image
    content.append(section_title("Personalized Brain Network Mapping", doc))
    #content = brain_network_image(Brainnetwork_img, Legend_img, doc, content)
    content = brain_network_image(Brainnetwork_img, Networkpie_img, Legend_img, doc, content)
    content.append(Spacer(1, 0.1 * inch))
    content.append(Paragraph(Description_brainnetwork, normal))
    content.append(Spacer(1, 0.3 * inch))

    # page break
    content.append(PageBreak())

    # Best target section
    content.append(section_title("Personalized Targets", doc))
    content = brain_best_target(Braintargetbest_img, FCpercentile_img, Distpercentile_img, doc, content)
    content.append(Paragraph(Description_target, normal))

    content.append(PageBreak())

    # append a "APPENDIX" heading to the left
    appendix_style = ParagraphStyle(
        name='AppendixHeading',
        parent=styles['Heading1'],
        fontSize=16,
        leftIndent=0,
        spaceAfter=12,
        spaceBefore=0,
        alignment=0  # 0 = left, 1 = center, 2 = right
    )
    content.append(Paragraph("<b>APPENDIX</b>", appendix_style))
    # Target information
    content.append(section_title("M1 Target locations", doc))
    content.append(load_image(M1_target_img, doc))

    content.append(Spacer(1, 0.3 * inch))

    content.append(section_title("Depression Target locations", doc))
    content.append(load_image(Depression_target_img, doc))
    content.append(Spacer(1, 0.1 * inch))


    # MRI information
    content.append(section_title("MRI Information", doc))
    content.append(mri_info_table(mri_info, doc))
    content.append(Spacer(1, 0.4 * inch))

    # Optional: add a PageBreak between sections
    # content.append(PageBreak())

    # Build the PDF WITH header every page
    license_number = patient_info.get("License Number", "SR-R-XXXXX")
    header_callable = partial(draw_header, license_number=license_number)
    doc.build(content, onFirstPage=header_callable, onLaterPages=header_callable)

    print("Report generated successfully at:", os.path.join(REPORT_DIR, "brain_report.pdf"))

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Process patient and analysis info.")
    
    # Patient info args
    parser.add_argument("--patient_name", required=True)
    parser.add_argument("--nric", required=True)
    parser.add_argument("--gender", required=True)
    parser.add_argument("--dob", required=True)  # date of birth
    parser.add_argument("--institution_name", required=True)
    parser.add_argument("--account_number", required=True)
    parser.add_argument("--license_number", required=True)
    
    # Analysis info args
    parser.add_argument("--subname", required=True)
    parser.add_argument("--timepoint", default="t0")
    parser.add_argument("--groupname", default="")
    parser.add_argument("--reducemem", default="0")
    
    args = parser.parse_args()

    patient_info = {
        "Patient Name": args.patient_name,
        "NRIC": args.nric,
        "Gender": args.gender,
        "Date of Birth": args.dob,
        "Report Date": datetime.today().strftime("%Y-%m-%d-%H:%M:%S"),
        "Institution Name": args.institution_name,
        "Account Number": args.account_number,
        "License Number": args.license_number,
    }
    
    analysis_info = {
        "subname": args.subname,
        "timepoint": args.timepoint,
        "groupname": args.groupname,
        "reducemem": args.reducemem,
    }

    # if reducemem is set to True, use the LITE version of the report
    if analysis_info["reducemem"] == "1":
        RESULTS_DIR = os.path.join(B1N_OUT_DIR, analysis_info["groupname"], "TMS_results",
                                analysis_info["subname"] + "_" + analysis_info["timepoint"],
                                "target_results", "group_weight", "MSHBM_scalp_target_results_LITE")
    else:
        RESULTS_DIR = os.path.join(B1N_OUT_DIR, analysis_info["groupname"], "TMS_results",
                                analysis_info["subname"] + "_" + analysis_info["timepoint"],
                                "target_results", "group_weight", "MSHBM_scalp_target_results")
    REPORT_DIR = os.path.join(RESULTS_DIR, "report")

    build_B1N_report(patient_info, analysis_info)
