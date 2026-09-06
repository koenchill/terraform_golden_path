"""Build the modular Terraform onboarding playbook as a Word document."""

from pathlib import Path

from docx import Document
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_LINE_SPACING
from docx.oxml.ns import qn
from docx.oxml import OxmlElement
from docx.shared import Inches, Pt, RGBColor

NAVY = RGBColor(0x1B, 0x3A, 0x4B)
SLATE = RGBColor(0x33, 0x3A, 0x40)
MUTED = RGBColor(0x5C, 0x63, 0x6A)
ACCENT = RGBColor(0x0B, 0x5C, 0x6B)
WHITE = RGBColor(0xFF, 0xFF, 0xFF)
HEADER_BG = "1B3A4B"
ALT_ROW = "F4F6F7"
RULE_BG = "E8F1F3"


def set_run_font(run, name="Calibri", size=11, bold=False, color=SLATE, italic=False):
    run.font.name = name
    run._element.rPr.rFonts.set(qn("w:eastAsia"), name)
    run.font.size = Pt(size)
    run.bold = bold
    run.italic = italic
    run.font.color.rgb = color


def shade_cell(cell, hex_color):
    tc = cell._tc
    tcPr = tc.get_or_add_tcPr()
    shd = OxmlElement("w:shd")
    shd.set(qn("w:fill"), hex_color)
    shd.set(qn("w:val"), "clear")
    tcPr.append(shd)


def set_cell_borders(cell):
    tc = cell._tc
    tcPr = tc.get_or_add_tcPr()
    borders = OxmlElement("w:tcBorders")
    for edge in ("top", "left", "bottom", "right"):
        el = OxmlElement(f"w:{edge}")
        el.set(qn("w:val"), "single")
        el.set(qn("w:sz"), "4")
        el.set(qn("w:space"), "0")
        el.set(qn("w:color"), "D0D5D8")
        borders.append(el)
    tcPr.append(borders)


def add_page_number(paragraph):
    run = paragraph.add_run()
    fld_begin = OxmlElement("w:fldChar")
    fld_begin.set(qn("w:fldCharType"), "begin")
    instr = OxmlElement("w:instrText")
    instr.set(qn("xml:space"), "preserve")
    instr.text = " PAGE "
    fld_end = OxmlElement("w:fldChar")
    fld_end.set(qn("w:fldCharType"), "end")
    run._r.append(fld_begin)
    run._r.append(instr)
    run._r.append(fld_end)
    set_run_font(run, size=9, color=MUTED)


def heading(doc, text, level=1):
    p = doc.add_heading(text, level=level)
    for run in p.runs:
        set_run_font(run, size=18 if level == 1 else 14 if level == 2 else 12, bold=True, color=NAVY)
    p.paragraph_format.space_before = Pt(16 if level == 1 else 12)
    p.paragraph_format.space_after = Pt(8)
    return p


def body(doc, text, *, bold=False, italic=False, space_after=8):
    p = doc.add_paragraph()
    run = p.add_run(text)
    set_run_font(run, bold=bold, italic=italic)
    p.paragraph_format.space_after = Pt(space_after)
    p.paragraph_format.line_spacing_rule = WD_LINE_SPACING.SINGLE
    return p


def bullet(doc, text, level=0):
    p = doc.add_paragraph(style="List Bullet")
    p.clear()
    run = p.add_run(text)
    set_run_font(run)
    p.paragraph_format.left_indent = Inches(0.25 + 0.25 * level)
    p.paragraph_format.space_after = Pt(3)
    return p


def numbered(doc, text):
    p = doc.add_paragraph(style="List Number")
    p.clear()
    run = p.add_run(text)
    set_run_font(run)
    p.paragraph_format.space_after = Pt(4)
    return p


def code_block(doc, text):
    p = doc.add_paragraph()
    run = p.add_run(text)
    set_run_font(run, name="Consolas", size=9, color=NAVY)
    p.paragraph_format.left_indent = Inches(0.2)
    p.paragraph_format.space_before = Pt(4)
    p.paragraph_format.space_after = Pt(10)
    p.paragraph_format.line_spacing = 1.15
    shading = OxmlElement("w:shd")
    shading.set(qn("w:fill"), "F4F6F7")
    shading.set(qn("w:val"), "clear")
    p._p.get_or_add_pPr().append(shading)
    return p


def callout(doc, title, text):
    table = doc.add_table(rows=1, cols=1)
    table.alignment = WD_TABLE_ALIGNMENT.CENTER
    cell = table.cell(0, 0)
    shade_cell(cell, RULE_BG)
    set_cell_borders(cell)
    p = cell.paragraphs[0]
    t = p.add_run(title + ". ")
    set_run_font(t, size=11, bold=True, color=ACCENT)
    b = p.add_run(text)
    set_run_font(b, size=11)
    doc.add_paragraph()


def add_table(doc, headers, rows):
    table = doc.add_table(rows=1 + len(rows), cols=len(headers))
    table.alignment = WD_TABLE_ALIGNMENT.CENTER
    table.autofit = True
    for i, header in enumerate(headers):
        cell = table.rows[0].cells[i]
        shade_cell(cell, HEADER_BG)
        set_cell_borders(cell)
        p = cell.paragraphs[0]
        run = p.add_run(header)
        set_run_font(run, size=10, bold=True, color=WHITE)
    for r_idx, row in enumerate(rows):
        for c_idx, value in enumerate(row):
            cell = table.rows[r_idx + 1].cells[c_idx]
            set_cell_borders(cell)
            if r_idx % 2 == 1:
                shade_cell(cell, ALT_ROW)
            p = cell.paragraphs[0]
            run = p.add_run(value)
            set_run_font(run, size=9)
    doc.add_paragraph()
    return table


def build(path: Path):
    doc = Document()

    section = doc.sections[0]
    section.top_margin = Inches(0.85)
    section.bottom_margin = Inches(0.85)
    section.left_margin = Inches(1.0)
    section.right_margin = Inches(1.0)

    header = section.header.paragraphs[0]
    header.alignment = WD_ALIGN_PARAGRAPH.LEFT
    hr = header.add_run("Terraform Golden Path  |  Modular Application Playbook")
    set_run_font(hr, size=9, color=MUTED)

    footer = section.footer.paragraphs[0]
    footer.alignment = WD_ALIGN_PARAGRAPH.RIGHT
    fr = footer.add_run("Internal use  ·  Application names omitted  ·  Page ")
    set_run_font(fr, size=9, color=MUTED)
    add_page_number(footer)

    title = doc.add_paragraph()
    title.alignment = WD_ALIGN_PARAGRAPH.LEFT
    r = title.add_run("Modular Terraform Playbook")
    set_run_font(r, size=26, bold=True, color=NAVY)
    title.paragraph_format.space_after = Pt(4)

    subtitle = doc.add_paragraph()
    r = subtitle.add_run(
        "How to replicate this approach for many additional applications — "
        "without copying modules or naming existing stacks."
    )
    set_run_font(r, size=12, italic=True, color=MUTED)
    subtitle.paragraph_format.space_after = Pt(12)

    meta = doc.add_paragraph()
    for label, value in (
        ("Audience", "Platform / DevSecOps engineers onboarding new VM or appliance workloads"),
        ("Scope", "infra/terraform modules, stacks, and pipeline"),
        ("Scale target", "Tens of applications using one shared module library"),
    ):
        run = meta.add_run(f"{label}: ")
        set_run_font(run, size=10, bold=True, color=NAVY)
        run = meta.add_run(f"{value}    ")
        set_run_font(run, size=10, color=SLATE)
    meta.paragraph_format.space_after = Pt(10)

    callout(
        doc,
        "The rule",
        "Never copy a module into an application folder. Compose existing modules "
        "from infra/terraform/modules. A new application is a new stack folder, "
        "one pipeline registration entry, and one CI validate path.",
    )

    heading(doc, "1. What this architecture is", 1)
    body(
        doc,
        "This repository deploys applications as composition, not as forks. "
        "Shared modules own AWS resource logic. Each application is a thin stack "
        "that only selects modules and passes variables. A central pipeline stack "
        "registers applications so CodeCommit, CodeBuild, and CodePipeline are "
        "created the same way every time.",
    )
    add_table(
        doc,
        ["Layer", "Path", "Owns", "Change when"],
        [
            [
                "Modules",
                "infra/terraform/modules/",
                "Reusable AWS building blocks",
                "A capability is missing or a default must change for every app",
            ],
            [
                "Stacks",
                "infra/terraform/stacks/<App>/",
                "Which modules this app uses and how they connect",
                "A new application is added or its topology changes",
            ],
            [
                "Pipeline",
                "infra/terraform/pipeline/",
                "CodeCommit, CodeBuild, CodePipeline, state bucket, IAM",
                "A new application must be planned and applied in AWS",
            ],
        ],
    )
    body(
        doc,
        "Module source from a stack is always a relative path: ../../modules/<Name>. "
        "Do not invent a second module tree. A legacy folder name may appear in "
        "scanner skip lists; new work uses infra/terraform/modules only.",
    )

    heading(doc, "2. Shared module catalog", 1)
    body(
        doc,
        "Use a module when the capability already exists. Add a new shared module "
        "only when several applications need the same AWS resource type.",
    )
    add_table(
        doc,
        ["Module", "Use when", "Must pass", "Built-in defaults"],
        [
            [
                "EC2_Instance",
                "Any VM or appliance",
                "ami_image, instance_type, subnet_id, resource_name",
                "Detailed monitoring on; EBS encrypted by default",
            ],
            [
                "SecurityGroup",
                "Every instance or RDS that needs ports",
                "name, description, vpc_id, allowed_cidr_blocks",
                "World-open only on ports 80/443; admin ports rewritten or dropped",
            ],
            [
                "DLMLifecycleRole + DLMPolicy",
                "Scheduled EBS snapshots",
                "name, execution_role_arn, target_tag",
                "Daily create, 7-day retain, tag-targeted",
            ],
            [
                "Lambda InstanceShutOff / InstanceTurnOn",
                "Office-hours stop/start",
                "instances, cron, account_id",
                "python3.10; enable only when the instance list is non-empty",
            ],
            [
                "RDS",
                "Managed database",
                "name, identifier, username, instance_class, engine, engine_version, subnets",
                "Storage encrypted; minor upgrades; copy tags to snapshot",
            ],
            [
                "SecretsManager",
                "Secrets that must not live in .tf",
                "name, secret_string",
                "Create only when the secrets map is non-empty",
            ],
            [
                "AMI / AMI_From_Instance",
                "Capture a golden image",
                "name, source_instance_id",
                "Snapshot without reboot",
            ],
            [
                "SSM_Document",
                "Pre/post backup or config documents",
                "name, content",
                "Command document, YAML format",
            ],
            [
                "S3",
                "Application-owned bucket",
                "bucket_name",
                "Versioning, public access block, AES-256",
            ],
        ],
    )

    heading(doc, "Always compose", 2)
    bullet(doc, "provider.tf with hashicorp/aws ~> 4.16")
    bullet(doc, 'Empty backend "s3" {}')
    bullet(doc, "assume_role to TerraformDeploymentRole")
    bullet(doc, "account_id, allowed_cidr_blocks, tags.Project")
    bullet(doc, "SecurityGroup + EC2_Instance for VM or appliance apps")

    heading(doc, "Compose only if needed", 2)
    bullet(doc, "DLM when backup_status tags are set")
    bullet(doc, "Lambda schedulers when cron windows exist")
    bullet(doc, "RDS when password and subnets are both supplied")
    bullet(doc, "SecretsManager when app_secrets is non-empty")
    bullet(doc, "AMI or SSM for image capture or documents")
    bullet(doc, "hashicorp/archive only if Lambda modules are used")

    heading(doc, "3. Security group sanitizer", 1)
    body(
        doc,
        "Centralized in modules/SecurityGroup. This is the OWASP A01/A05 control "
        "every stack inherits. Do not reimplement it in a stack.",
    )
    bullet(doc, "Ports in public_web_ports (default 80 and 443) may remain 0.0.0.0/0.")
    bullet(
        doc,
        "Any other ingress that includes 0.0.0.0/0 is rewritten to allowed_cidr_blocks "
        "when that list is non-empty.",
    )
    bullet(doc, "IPv6 ::/0 is stripped on non-web ports.")
    bullet(
        doc,
        "If allowed_cidr_blocks is empty, non-web rules that would only allow the "
        "internet are dropped. SSH, RDP, and database ports silently disappear.",
    )
    body(
        doc,
        "Restricted ports enforced by scripts/owasp_iac_checks.py include 22, 3389, "
        "1433, 1521, 1522, 2484, 3306, 5432, 445, 25, 139, 135, 5985, 5986, and 27017. "
        "Application ports such as 8000–8080 are not in that list; review them explicitly "
        "if you write them as world-open.",
    )

    heading(doc, "4. Eight steps to add one application", 1)
    body(
        doc,
        "Repeat this for every additional application. Do not fork modules.",
    )

    heading(doc, "Step 1 — Create a stack folder", 2)
    body(
        doc,
        "Create infra/terraform/stacks/<Prefix>_<ShortName>/ with exactly three files: "
        "provider.tf, variables.tf, and main.tf. Use hyphens or underscores only. "
        "Spaces break CI paths and AWS resource names.",
    )

    heading(doc, "Step 2 — Copy the provider contract", 2)
    body(doc, "Every application stack uses the same provider block:")
    code_block(
        doc,
        "terraform {\n"
        '  required_version = ">= 1.2.0"\n\n'
        "  required_providers {\n"
        "    aws = {\n"
        '      source  = "hashicorp/aws"\n'
        '      version = "~> 4.16"\n'
        "    }\n"
        "    # Include archive only when using Lambda start/stop modules\n"
        "    archive = {\n"
        '      source  = "hashicorp/archive"\n'
        '      version = ">= 2.0"\n'
        "    }\n"
        "  }\n\n"
        '  backend "s3" {}\n'
        "}\n\n"
        'provider "aws" {\n'
        "  region = var.aws_region\n\n"
        "  assume_role {\n"
        '    role_arn     = "arn:aws:iam::${var.account_id}:role/TerraformDeploymentRole"\n'
        '    session_name = "terraform"\n'
        "  }\n"
        "}",
    )
    body(
        doc,
        "The empty backend is intentional. Bucket, key, and region are supplied at "
        "terraform init with -backend-config. Do not commit account-specific backend "
        "values into the golden-path repo.",
    )

    heading(doc, "Step 3 — Declare stack variables, not resources", 2)
    body(doc, "Required at apply time:")
    bullet(doc, "account_id")
    bullet(doc, "VPC: either vpc_id or networking.vpc_id")
    bullet(doc, "allowed_cidr_blocks")
    bullet(doc, "One or more instance lists (type = any, default [])")
    bullet(doc, "tags, including Project (used as team_name)")
    body(doc, "Optional maps, all defaulting to empty or null so unused features create nothing:")
    bullet(doc, "dlm_policy")
    bullet(doc, "start / stop Lambda (enable, cron)")
    bullet(doc, "app_secrets (sensitive map)")
    bullet(doc, "rds (password defaults to null)")
    bullet(doc, "AMI source instance")
    body(
        doc,
        "Keep secrets sensitive. Never commit dummy passwords. The OWASP script fails "
        'literals such as password, welcome1, admin, or changeme.',
    )

    heading(doc, "Step 4 — Compose modules in main.tf", 2)
    numbered(doc, "SecurityGroup first. Pass allowed_cidr_blocks. Admin and database ports use that list, not 0.0.0.0/0.")
    numbered(doc, "EC2_Instance with count = length(var.instances), or one module block per tier.")
    numbered(
        doc,
        "Merge { backup_status = \"<tag>\" } into instance tags. Set DLMPolicy.target_tag to the same string.",
    )
    numbered(
        doc,
        "Optional: DLM role + policy, Lambda start/stop (enable only when instances exist), "
        "Secrets Manager (count when app_secrets is non-empty), RDS (count when subnets and password are set), AMI, SSM.",
    )
    body(doc, "Typical VM appliance composition:")
    code_block(
        doc,
        'module "instances" {\n'
        '  source             = "../../modules/EC2_Instance"\n'
        "  count              = length(var.instances)\n"
        "  security_group_ids = concat([module.app_security_group.id], var.org_security_groups)\n"
        '  instance_type      = lookup(var.instances[count.index], "instance_type", null)\n'
        '  resource_name      = lookup(var.instances[count.index], "name", null)\n'
        "  subnet_id          = var.networking.subnet_id[0]\n"
        '  ami_image          = lookup(var.instances[count.index], "ami_image", null)\n'
        "  team_name          = var.tags.Project\n"
        "  tags = merge(\n"
        '    { backup_status = lookup(var.instances[count.index], "backup_status", "daily_backup_policy") },\n'
        "    var.tags\n"
        "  )\n"
        "}",
    )

    heading(doc, "Step 5 — Register the application in the pipeline", 2)
    body(
        doc,
        "Add one object to application_pipelines in infra/terraform/pipeline/terraform.tfvars.",
    )
    code_block(
        doc,
        "{\n"
        '  application_name = "vendor-appliance"\n'
        '  repository_name  = "vendor-appliance"  # optional; defaults to application_name\n'
        "}",
    )
    body(
        doc,
        "That creates a CodeCommit repository, <name>-plan, <name>-apply, and <name>-pipeline. "
        "Today the pipeline stack uses count = length(var.application_pipelines). "
        "Before you add many applications, switch to for_each keyed by application_name. "
        "Inserting into the middle of a count list recreates existing pipelines.",
    )

    heading(doc, "Step 6 — Register the stack in CI", 2)
    body(
        doc,
        "Add infra/terraform/stacks/<folder> to the terraform-validate matrix in "
        ".github/workflows/ci-devsecops.yml. At tens of stacks, replace the hardcoded "
        "list with directory discovery so a forgotten matrix entry does not skip validate.",
    )

    heading(doc, "Step 7 — Validate before the first apply", 2)
    code_block(
        doc,
        "cd infra/terraform/stacks/<folder>\n"
        "terraform init -backend=false\n"
        "terraform validate\n\n"
        "# from repository root\n"
        "terraform fmt -check -recursive\n"
        "python scripts/owasp_iac_checks.py",
    )
    body(
        doc,
        "CI also runs Checkov (HIGH/CRITICAL), Trivy config and filesystem scans, "
        "and Gitleaks on the working tree and git history.",
    )

    heading(doc, "Step 8 — Bootstrap backend, then apply", 2)
    numbered(doc, "Apply the pipeline stack first so the state bucket and IAM roles exist.")
    numbered(doc, "Init each application stack with -backend-config for bucket, key, and region. Use a unique key per stack.")
    numbered(doc, "Supply account_id, CIDRs, AMIs, and secrets at apply time. Never commit them.")
    numbered(
        doc,
        "The current pipeline goes Plan then Apply with no manual gate. Add a manual approval stage before this is how you ship production applications.",
    )

    heading(doc, "5. Instance object shape", 1)
    body(
        doc,
        "Instance lists are type = any with default []. Each item is looked up by key "
        "so unused fields stay optional.",
    )
    add_table(
        doc,
        ["Field", "Required", "Notes"],
        [
            ["name", "Yes", "Becomes resource_name and the Name tag"],
            ["ami_image", "Yes", "Vendor AMI or an AMI this stack captured"],
            ["instance_type", "Yes", "Passed straight to EC2_Instance"],
            ["subnet_id", "Usually", "Or a shared networking.subnet_id list"],
            ["key_pair", "No", "Null if SSM-only access"],
            ["private_ip", "No", "Static IP when the appliance requires it"],
            ["root_options / volume_options", "No", "size, type, encrypted, device_name"],
            ["backup_status", "If DLM", "Must match DLMPolicy.target_tag"],
            ["instance_profile", "No", "IAM instance profile name"],
        ],
    )

    heading(doc, "6. Gates every new stack must pass", 1)
    heading(doc, "Automated (CI)", 2)
    bullet(doc, "terraform fmt -check -recursive")
    bullet(doc, "terraform init -backend=false && terraform validate")
    bullet(doc, "Checkov HIGH/CRITICAL, with the golden-path skip list in .checkov.yaml")
    bullet(doc, "Trivy configuration and filesystem scans")
    bullet(doc, "Gitleaks on the working tree and git history")
    bullet(doc, "scripts/owasp_iac_checks.py (no dummy passwords, no world-open admin ports, sanitizer markers present)")

    heading(doc, "Human (before apply)", 2)
    bullet(doc, "allowed_cidr_blocks is a real admin network, not an empty list")
    bullet(doc, "No password literals in .tf or committed tfvars")
    bullet(doc, "CodeCommit repository name matches the pipeline entry")
    bullet(doc, "Backend key is unique per stack")
    bullet(doc, "Confirm whether Plan should still auto-apply")

    heading(doc, "7. Scale this to many applications", 1)
    callout(
        doc,
        "Do this before the tenth new stack",
        "Pipeline registration uses count on the application list. Reordering or "
        "inserting in the middle recreates pipelines. Switch to for_each keyed by "
        "application_name, and sanitize names (spaces to hyphens) so AWS resource "
        "names stay valid.",
    )
    add_table(
        doc,
        ["Risk", "What happens", "Do this instead"],
        [
            [
                "Spaces in folder or application_name",
                "Broken CI paths, invalid CodeBuild names",
                "Hyphens only: EC_VendorAppliance, vendor-appliance",
            ],
            [
                "count on pipeline or instance lists",
                "Index shift destroys live AWS resources",
                "for_each keyed by name; keep list order stable until then",
            ],
            [
                "Hardcoded CI matrix of every stack path",
                "New stacks silently skip validate",
                "Discover infra/terraform/stacks/* in the workflow",
            ],
            [
                "allowed_cidr_blocks left empty",
                "SSH, RDP, and database rules are dropped",
                "Require the list at apply; fail closed in review",
            ],
            [
                "Copying modules per application",
                "Dozens of copies to patch for one security fix",
                "Change modules/ once; stacks only pass variables",
            ],
            [
                "Wrong provider source",
                "Init fails or pulls the wrong registry",
                'source = "hashicorp/aws"',
            ],
            [
                "Missing archive provider",
                "Stacks with Lambda modules fail validate",
                "Add hashicorp/archive when those modules are used",
            ],
            [
                "Fixing DLM snapshot ARNs",
                "Broken IAM if you collapse the double colon",
                "Keep arn:aws:ec2:*::snapshot/* — it is correct",
            ],
        ],
    )

    heading(doc, "8. Checklist for each new application", 1)
    for item in (
        "Stack folder created with provider.tf, variables.tf, and main.tf",
        "Folder and application_name contain no spaces",
        "Modules sourced from ../../modules/<Name> only",
        "allowed_cidr_blocks declared and passed to every SecurityGroup",
        "Optional features gated so empty inputs create zero resources",
        "No secrets committed; RDS password remains null until apply",
        "Pipeline entry added (prefer for_each by name)",
        "CI validate path added or discovered automatically",
        "terraform fmt, validate, and OWASP script pass locally",
        "Unique state key reserved; pipeline stack already applied",
    ):
        bullet(doc, item)

    heading(doc, "9. Quick reference — module source paths", 1)
    add_table(
        doc,
        ["From a stack main.tf", "Path"],
        [
            ["EC2", "../../modules/EC2_Instance"],
            ["Security group", "../../modules/SecurityGroup"],
            ["RDS", "../../modules/RDS"],
            ["DLM role", "../../modules/DLMLifecycleRole"],
            ["DLM policy", "../../modules/DLMPolicy"],
            ["Lambda stop", "../../modules/Lambda/InstanceShutOff"],
            ["Lambda start", "../../modules/Lambda/InstanceTurnOn"],
            ["Secrets", "../../modules/SecretsManager"],
            ["AMI", "../../modules/AMI/AMI_From_Instance"],
            ["SSM document", "../../modules/SSM_Document"],
            ["S3 (app bucket)", "../../modules/S3"],
        ],
    )
    add_table(
        doc,
        ["From the pipeline main.tf", "Path"],
        [
            ["State bucket", "./Modules/S3Bucket"],
            ["Application pipeline", "./Modules/ApplicationPipeline"],
            ["Platform pipeline", "./Modules/DevOpsPipeline"],
        ],
    )

    heading(doc, "10. What not to do", 1)
    bullet(doc, "Do not copy a stack folder and leave application-specific names, CIDRs, or secrets inside it.")
    bullet(doc, "Do not add raw aws_* resources in a stack when a shared module already exists.")
    bullet(doc, "Do not put dummy passwords in Terraform to make validate happy.")
    bullet(doc, "Do not treat Kubernetes as the runtime for these VM/appliance workloads. Terraform is required; Docker is CI-only.")
    bullet(doc, "Do not apply an application stack before the pipeline stack has created the state bucket and roles.")

    note = doc.add_paragraph()
    run = note.add_run(
        "Source: infra/terraform modules, stacks, and pipeline in this repository. "
        "Existing application names are omitted so this playbook can be reused."
    )
    set_run_font(run, size=9, italic=True, color=MUTED)

    path.parent.mkdir(parents=True, exist_ok=True)
    doc.save(path)


if __name__ == "__main__":
    out = Path(__file__).with_name("Modular_Terraform_Application_Playbook.docx")
    build(out)
    print(out)
