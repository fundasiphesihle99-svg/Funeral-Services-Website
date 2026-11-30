using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Text;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Asemukele_Funeral_Services.Account
{
    public partial class CustomerHome : Page
    {
        private const int MaxBeneficiaries = 13;

        public int CurrentBenStep
        {
            get { return ViewState["CurrentBenStep"] != null ? (int)ViewState["CurrentBenStep"] : 1; }
            set { ViewState["CurrentBenStep"] = value; }
        }

        private int ClientId
        {
            get { return Session["ClientID"] == null ? 0 : (int)Session["ClientID"]; }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!Security.Require(this, Security.RoleClient)) return;

            txtClaimDate.Attributes["min"] = DateTime.Today.AddDays(1).ToString("yyyy-MM-dd");

            if (!IsPostBack)
            {
                try
                {
                    Db.RefreshPolicyStatus(ClientId);
                    LoadPlanList();
                    LoadAll();
                    ShowOfficeResponses();
                }
                catch
                {
                    ShowError("Your account details could not be loaded. Please refresh the page or try again shortly.");
                }
            }
        }

        private void LoadAll()
        {
            LoadHeader();
            LoadBeneficiaries();
            LoadPaymentHistory();
            LoadClaimMembers();
            LoadClaims();
            ShowPlanDetails();
            lblBenCount.Text = BeneficiaryCount() + " of " + MaxBeneficiaries + " beneficiaries added.";
            if (txtPayAmount.Text.Length == 0) txtPayAmount.Text = CurrentMonthlyAmount().ToString("0.00");
        }

        private DataRow GetPolicyRow()
        {
            return Db.QueryRow(
                @"SELECT TOP 1 c.Client_Name, c.Client_Surname, c.Status AS ClientStatus, p.policyID, p.policyTypeID,
                         p.PolicyStatus, p.Registration_Date, t.typeName, t.monthlyAmount
                  FROM dbo.Client c
                  LEFT JOIN dbo.Policy p ON p.clientID = c.Client_ID
                  LEFT JOIN dbo.PolicyType t ON t.policyTypeID = p.policyTypeID
                  WHERE c.Client_ID = @c ORDER BY p.policyID DESC", Db.P("@c", ClientId));
        }

        private decimal CurrentMonthlyAmount()
        {
            DataRow r = GetPolicyRow();
            return (r == null || r["monthlyAmount"] == DBNull.Value) ? 0m : Convert.ToDecimal(r["monthlyAmount"]);
        }

        private void LoadHeader()
        {
            DataRow r = GetPolicyRow();
            if (r == null) return;

            lblCustomerName.Text = Server.HtmlEncode(r["Client_Name"] + " " + r["Client_Surname"]);
            lblPolicyNo.Text = r["policyID"] == DBNull.Value ? "-" : Convert.ToString(r["policyID"]);
            lblPolicyRef.Text = "#" + lblPolicyNo.Text;
            lblCurrentPlan.Text = r["typeName"] == DBNull.Value ? "-" : Server.HtmlEncode(Convert.ToString(r["typeName"]));
            lblPlanNow.Text = lblCurrentPlan.Text;
            lblMemberSince.Text = r["Registration_Date"] == DBNull.Value ? "-" : Convert.ToDateTime(r["Registration_Date"]).ToString("MMM yyyy");

            string policyStatus = Convert.ToString(r["PolicyStatus"]);
            bool policyActive = string.Equals(policyStatus, "Active", StringComparison.OrdinalIgnoreCase);
            bool clientActive = !string.Equals(Convert.ToString(r["ClientStatus"]), "Inactive", StringComparison.OrdinalIgnoreCase);
            lblAccountStatus.Text = !clientActive && policyActive ? "INACTIVE" : (policyStatus.Length == 0 ? "INACTIVE" : Server.HtmlEncode(policyStatus.ToUpper()));
            lblAccountStatus.CssClass = (policyActive && clientActive) ? "status-badge-active" : "status-badge-pending";
        }

        private void ShowOfficeResponses()
        {
            DataTable dt = Db.Query(
                @"SELECT ClaimID, Status, ResponseMessage FROM dbo.Claim
                  WHERE ClientID = @c AND ResponseSeen = 0 AND ResponseMessage IS NOT NULL ORDER BY ClaimID",
                Db.P("@c", ClientId));
            if (dt.Rows.Count == 0) return;

            StringBuilder sb = new StringBuilder();
            foreach (DataRow r in dt.Rows)
            {
                sb.Append("Claim CLM-").Append(r["ClaimID"]).Append(" (").Append(Server.HtmlEncode(Convert.ToString(r["Status"]))).Append("): ")
                  .Append(Server.HtmlEncode(Convert.ToString(r["ResponseMessage"]))).Append("<br />");
            }
            litResponses.Text = sb.ToString();
            phResponses.Visible = true;
            Db.Execute("UPDATE dbo.Claim SET ResponseSeen = 1 WHERE ClientID = @c AND ResponseSeen = 0", Db.P("@c", ClientId));
        }

        public string GetStepClass(int stepNumber)
        {
            if (CurrentBenStep == stepNumber) return "active";
            if (CurrentBenStep > stepNumber) return "completed";
            return "";
        }

        private void ShowAlert(string message)
        {
            phError.Visible = false;
            phAlert.Visible = true;
            litAlertMessage.Text = Server.HtmlEncode(message);
        }

        private void ShowError(string message)
        {
            phAlert.Visible = false;
            phError.Visible = true;
            litErrorMessage.Text = Server.HtmlEncode(message);
        }

        private int BeneficiaryCount()
        {
            return Db.ScalarInt("SELECT COUNT(*) FROM dbo.Beneficiary WHERE ClientID = @c", Db.P("@c", ClientId));
        }

        private static string LikeEscape(string s)
        {
            return s.Replace("[", "[[]").Replace("%", "[%]").Replace("_", "[_]");
        }

        private void LoadBeneficiaries()
        {
            string search = txtSearchBeneficiary.Text.Trim();
            string like = "%" + LikeEscape(search) + "%";
            DataTable dt = Db.Query(
                @"SELECT FirstName AS Name, LastName AS Surname, IDNumber, ISNULL(Status, 'Active') AS Status
                  FROM dbo.Beneficiary
                  WHERE ClientID = @c AND (@s = '' OR FirstName LIKE @like OR LastName LIKE @like OR IDNumber LIKE @like
                                           OR (FirstName + ' ' + LastName) LIKE @like)
                  ORDER BY BeneficiaryID",
                Db.P("@c", ClientId), Db.P("@s", search), Db.P("@like", like));
            gvBeneficiaries.DataSource = dt;
            gvBeneficiaries.DataBind();
        }

        private string ValidateBeneficiaryDetails()
        {
            string first = txtBenName.Text.Trim(), last = txtBenSurname.Text.Trim(), id = txtBenId.Text.Trim();
            string error = Validator.First(
                Validator.Name(first, "Beneficiary first name"),
                Validator.Name(last, "Beneficiary surname"),
                Validator.SaId(id, "Beneficiary ID number"));
            if (error != null) return error;

            if (BeneficiaryCount() >= MaxBeneficiaries)
                return "You have reached the limit of " + MaxBeneficiaries + " beneficiaries.";

            if (Db.ScalarInt("SELECT COUNT(*) FROM dbo.Beneficiary WHERE IDNumber = @id", Db.P("@id", id)) > 0)
                return "A beneficiary with this ID number has already been added.";
            if (Db.ScalarInt("SELECT COUNT(*) FROM dbo.Client WHERE ID_Number = @id", Db.P("@id", id)) > 0)
                return "This ID number belongs to a policy holder and cannot be added as a beneficiary.";
            return null;
        }

        protected void btnBenNextToUpload_Click(object sender, EventArgs e)
        {
            hfActiveTab.Value = "beneficiaries";
            try
            {
                string error = ValidateBeneficiaryDetails();
                if (error != null) { ShowError(error); return; }
            }
            catch { ShowError("Could not check the beneficiary details. Please try again."); return; }

            phError.Visible = false;
            CurrentBenStep = 2;
            mvBeneficiary.SetActiveView(vwBenStep2);
        }

        protected void btnBenSubmitDoc_Click(object sender, EventArgs e)
        {
            hfActiveTab.Value = "beneficiaries";
            string error = Validator.Document(fileBenId, "the beneficiary's ID document");
            if (error != null) { ShowError(error); return; }

            string first = txtBenName.Text.Trim(), last = txtBenSurname.Text.Trim(), id = txtBenId.Text.Trim();
            try
            {
                error = ValidateBeneficiaryDetails();
                if (error != null)
                {
                    ShowError(error);
                    CurrentBenStep = 1;
                    mvBeneficiary.SetActiveView(vwBenStep1);
                    return;
                }

                using (DbTx tx = new DbTx())
                {
                    int benId = tx.Insert("dbo.Beneficiary", "BeneficiaryID", new Dictionary<string, object>
                    {
                        { "FirstName", first }, { "LastName", last }, { "IDNumber", id },
                        { "ClientID", ClientId }, { "Status", "Active" }
                    });
                    tx.Execute(
                        @"INSERT INTO dbo.ClientDocument (ClientID, BeneficiaryID, FirstName, LastName, DocumentType, FileName, ContentType, FileData)
                          VALUES (@c, @b, @f, @l, 'Beneficiary ID', @fn, @ct, @data)",
                        Db.P("@c", ClientId), Db.P("@b", benId), Db.P("@f", first), Db.P("@l", last),
                        Db.P("@fn", System.IO.Path.GetFileName(fileBenId.FileName)),
                        Db.P("@ct", Validator.ContentTypeFor(fileBenId.FileName)),
                        new SqlParameter("@data", SqlDbType.VarBinary, -1) { Value = fileBenId.FileBytes });
                    tx.Commit();
                }
            }
            catch
            {
                ShowError("The beneficiary could not be saved. Nothing was added - please try again.");
                return;
            }

            phError.Visible = false;
            CurrentBenStep = 3;
            mvBeneficiary.SetActiveView(vwBenStep3);
            LoadBeneficiaries();
            LoadClaimMembers();
            lblBenCount.Text = BeneficiaryCount() + " of " + MaxBeneficiaries + " beneficiaries added.";
        }

        protected void btnAddAnotherBen_Click(object sender, EventArgs e)
        {
            hfActiveTab.Value = "beneficiaries";
            txtBenName.Text = "";
            txtBenSurname.Text = "";
            txtBenId.Text = "";
            CurrentBenStep = 1;
            mvBeneficiary.SetActiveView(vwBenStep1);
            lblBenCount.Text = BeneficiaryCount() + " of " + MaxBeneficiaries + " beneficiaries added.";
        }

        protected void btnSearchBeneficiary_Click(object sender, EventArgs e)
        {
            hfActiveTab.Value = "beneficiaries";
            LoadBeneficiaries();
        }

        private void LoadPlanList()
        {
            ddlPlanSelection.Items.Clear();
            foreach (DataRow plan in Db.GetPlans().Rows)
            {
                ddlPlanSelection.Items.Add(new ListItem(
                    plan["typeName"] + " - R" + Convert.ToDecimal(plan["monthlyAmount"]).ToString("0.##"),
                    Convert.ToString(plan["policyTypeID"])));
            }
            DataRow current = GetPolicyRow();
            if (current != null && current["policyTypeID"] != DBNull.Value)
            {
                ListItem item = ddlPlanSelection.Items.FindByValue(Convert.ToString(current["policyTypeID"]));
                if (item != null) ddlPlanSelection.SelectedValue = item.Value;
            }
        }

        private void ShowPlanDetails()
        {
            int planId;
            if (!int.TryParse(ddlPlanSelection.SelectedValue, out planId)) { litPlanDetails.Text = ""; return; }
            DataRow plan = Db.QueryRow("SELECT typeName, description, monthlyAmount FROM dbo.PolicyType WHERE policyTypeID = @p", Db.P("@p", planId));
            if (plan == null) { litPlanDetails.Text = ""; return; }

            StringBuilder sb = new StringBuilder();
            sb.Append("<strong>Selected: ").Append(Server.HtmlEncode(Convert.ToString(plan["typeName"]))).Append("</strong><br />");
            sb.Append("&bull; Monthly premium: R").Append(Convert.ToDecimal(plan["monthlyAmount"]).ToString("0.00")).Append("<br />");
            string[] parts = Convert.ToString(plan["description"]).Replace("\r", "").Split(new[] { "\n", " - " }, StringSplitOptions.RemoveEmptyEntries);
            foreach (string raw in parts)
            {
                string item = raw.Trim().TrimStart('-', ' ');
                if (item.Length > 0) sb.Append("&bull; ").Append(Server.HtmlEncode(item)).Append("<br />");
            }
            litPlanDetails.Text = sb.ToString();
        }

        protected void ddlPlanSelection_SelectedIndexChanged(object sender, EventArgs e)
        {
            hfActiveTab.Value = "plan";
            ShowPlanDetails();
        }

        protected void btnUpdatePlan_Click(object sender, EventArgs e)
        {
            hfActiveTab.Value = "plan";
            int planId;
            if (!int.TryParse(ddlPlanSelection.SelectedValue, out planId)) { ShowError("Please select a plan."); return; }

            try
            {
                DataRow plan = Db.QueryRow("SELECT typeName FROM dbo.PolicyType WHERE policyTypeID = @p", Db.P("@p", planId));
                if (plan == null) { ShowError("That plan is no longer available."); return; }

                int changed = Db.Execute("UPDATE dbo.Policy SET policyTypeID = @p WHERE clientID = @c", Db.P("@p", planId), Db.P("@c", ClientId));
                if (changed == 0)
                {
                    Db.Insert("dbo.Policy", "policyID", new Dictionary<string, object>
                    {
                        { "clientID", ClientId }, { "policyTypeID", planId }, { "PolicyStatus", "Active" }, { "Registration_Date", DateTime.Now }
                    });
                }

                ShowAlert("Insurance plan updated successfully to " + plan["typeName"] + "!");
                LoadHeader();
                txtPayAmount.Text = CurrentMonthlyAmount().ToString("0.00");
            }
            catch { ShowError("Your plan could not be changed. Please try again."); }
        }

        private void LoadPaymentHistory()
        {
            DataTable dt = Db.Query(
                @"SELECT PaymentID, CONVERT(varchar(10), PaymentDate, 120) AS PaymentDate,
                         'R' + CONVERT(varchar(20), Amount) AS Amount,
                         PaymentMethod AS Method,
                         'PAY-' + CAST(PaymentID AS varchar(10)) AS Reference,
                         'Successful' AS Status
                  FROM dbo.Payment WHERE ClientID = @c ORDER BY PaymentDate DESC, PaymentID DESC",
                Db.P("@c", ClientId));
            gvPaymentHistory.DataSource = dt;
            gvPaymentHistory.DataBind();
        }

        protected void gvPaymentHistory_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            hfActiveTab.Value = "payments";
            int paymentId;
            if (e.CommandName != "receipt" || !int.TryParse(Convert.ToString(e.CommandArgument), out paymentId)) return;
            try
            {
                string html = Receipts.Build(paymentId, "Asemukele Funeral Services", ClientId);
                if (html == null) { ShowError("That receipt could not be found."); return; }
                litReceiptHist.Text = html;
                pnlReceiptHist.Visible = true;
            }
            catch { ShowError("The receipt could not be loaded. Please try again."); }
        }

        protected void btnProcessPayment_Click(object sender, EventArgs e)
        {
            hfActiveTab.Value = "payonline";
            pnlReceiptPay.Visible = false;
            try
            {
                decimal amount = CurrentMonthlyAmount();
                if (amount <= 0) { ShowError("No plan amount was found for your policy. Please contact our office."); return; }

                string method = ddlPayMethod.SelectedItem.Text;
                int paymentId = Db.Insert("dbo.Payment", "PaymentID", new Dictionary<string, object>
                {
                    { "Amount", amount }, { "PaymentDate", DateTime.Today }, { "PaymentMethod", method }, { "ClientID", ClientId }
                });
                Db.RefreshPolicyStatus(ClientId);

                litReceiptPay.Text = Receipts.Build(paymentId, "Online payment", ClientId);
                pnlReceiptPay.Visible = true;
                ShowAlert("Payment of R" + amount.ToString("0.00") + " processed successfully via " + method + ". Reference: PAY-" + paymentId + ". Your receipt is below.");
                txtPayAmount.Text = amount.ToString("0.00");
                LoadPaymentHistory();
                LoadHeader();
            }
            catch { ShowError("Your payment could not be recorded. Please try again."); }
        }

        private void LoadClaimMembers()
        {
            string keep = ddlClaimBeneficiary.SelectedValue;
            ddlClaimBeneficiary.Items.Clear();
            ddlClaimBeneficiary.Items.Add(new ListItem("-- Select deceased member --", ""));

            DataRow client = Db.QueryRow("SELECT Client_Name, Client_Surname, ID_Number, Status FROM dbo.Client WHERE Client_ID = @c", Db.P("@c", ClientId));
            if (client != null && !string.Equals(Convert.ToString(client["Status"]), "Inactive", StringComparison.OrdinalIgnoreCase))
                ddlClaimBeneficiary.Items.Add(new ListItem(client["Client_Name"] + " " + client["Client_Surname"] + " (Policy holder)", "C:" + ClientId));

            DataTable bens = Db.Query(
                "SELECT BeneficiaryID, FirstName, LastName, IDNumber FROM dbo.Beneficiary WHERE ClientID = @c AND ISNULL(Status, 'Active') <> 'Inactive' ORDER BY BeneficiaryID",
                Db.P("@c", ClientId));
            foreach (DataRow b in bens.Rows)
            {
                string idn = Convert.ToString(b["IDNumber"]);
                ddlClaimBeneficiary.Items.Add(new ListItem(b["FirstName"] + " " + b["LastName"] + " (ID: " + (idn.Length > 6 ? idn.Substring(0, 6) + "..." : idn) + ")", "B:" + b["BeneficiaryID"]));
            }

            ListItem k = ddlClaimBeneficiary.Items.FindByValue(keep);
            if (k != null) ddlClaimBeneficiary.SelectedValue = keep;
        }

        private void LoadClaims()
        {
            DataTable dt = Db.Query(
                @"SELECT 'CLM-' + CAST(ClaimID AS varchar(10)) AS ClaimID, DeceasedName,
                         CONVERT(varchar(10), DateLogged, 120) AS DateLogged,
                         CONVERT(varchar(10), FuneralDate, 120) AS FuneralDate,
                         CONVERT(varchar(5), StartTime, 108) AS StartTime,
                         CONVERT(varchar(5), EndTime, 108) AS EndTime,
                         StreetName + ', ' + City AS Address, Status, ISNULL(ResponseMessage, '') AS Response
                  FROM dbo.Claim WHERE ClientID = @c ORDER BY ClaimID DESC",
                Db.P("@c", ClientId));
            gvClaimTracker.DataSource = dt;
            gvClaimTracker.DataBind();
        }

        protected void btnSubmitClaim_Click(object sender, EventArgs e)
        {
            hfActiveTab.Value = "claims";

            string member = ddlClaimBeneficiary.SelectedValue;
            string street = txtClaimStreet.Text.Trim(), city = txtClaimCity.Text.Trim();
            string province = txtClaimProvince.Text.Trim(), postal = txtClaimPostal.Text.Trim();

            DateTime funeralDate;
            bool dateOk = DateTime.TryParse(txtClaimDate.Text, System.Globalization.CultureInfo.InvariantCulture, System.Globalization.DateTimeStyles.None, out funeralDate);
            TimeSpan start, end;
            bool startOk = TimeSpan.TryParse(ddlStartTime.SelectedValue, out start);
            bool endOk = TimeSpan.TryParse(ddlEndTime.SelectedValue, out end);

            string error = Validator.First(
                string.IsNullOrEmpty(member) ? "Please select the deceased covered member." : null,
                Validator.Document(fileDeathLetter, "the letter of death"),
                Validator.Text(street, "Street name", 3, 100),
                Validator.Text(city, "City", 2, 50),
                Validator.Text(province, "Province", 3, 50),
                Validator.Postal(postal),
                !dateOk ? "Please choose the funeral date." : (funeralDate.Date <= DateTime.Today ? "Choose a funeral date after today. Today and earlier dates cannot be selected." : null),
                !startOk ? "Please select a start time." : null,
                !endOk ? "Please select an end time." : null,
                (startOk && endOk && end <= start) ? "The end time must be after the start time." : null);
            if (error != null) { ShowError(error); return; }

            try
            {
                string type, deceasedName, deceasedId, docFirst, docLast;
                int? beneficiaryId = null;
                if (member.StartsWith("C:"))
                {
                    DataRow c = Db.QueryRow("SELECT Client_Name, Client_Surname, ID_Number FROM dbo.Client WHERE Client_ID = @c", Db.P("@c", ClientId));
                    type = "Client";
                    docFirst = Convert.ToString(c["Client_Name"]); docLast = Convert.ToString(c["Client_Surname"]);
                    deceasedId = Convert.ToString(c["ID_Number"]);
                }
                else
                {
                    int benId;
                    if (!int.TryParse(member.Substring(2), out benId)) { ShowError("Please select the deceased covered member."); return; }
                    DataRow b = Db.QueryRow(
                        "SELECT BeneficiaryID, FirstName, LastName, IDNumber FROM dbo.Beneficiary WHERE BeneficiaryID = @b AND ClientID = @c AND ISNULL(Status, 'Active') <> 'Inactive'",
                        Db.P("@b", benId), Db.P("@c", ClientId));
                    if (b == null) { ShowError("That beneficiary was not found under your policy."); return; }
                    type = "Beneficiary";
                    beneficiaryId = benId;
                    docFirst = Convert.ToString(b["FirstName"]); docLast = Convert.ToString(b["LastName"]);
                    deceasedId = Convert.ToString(b["IDNumber"]);
                }
                deceasedName = docFirst + " " + docLast;

                object dup = type == "Client"
                    ? Db.Scalar("SELECT TOP 1 ClaimID FROM dbo.Claim WHERE ClientID = @c AND DeceasedType = 'Client' AND Status IN ('Pending', 'Approved')", Db.P("@c", ClientId))
                    : Db.Scalar("SELECT TOP 1 ClaimID FROM dbo.Claim WHERE ClientID = @c AND BeneficiaryID = @b AND Status IN ('Pending', 'Approved')", Db.P("@c", ClientId), Db.P("@b", beneficiaryId));
                if (dup != null) { ShowError("A claim for " + deceasedName + " is already pending or approved (CLM-" + dup + ")."); return; }

                Db.RefreshPolicyStatus(ClientId);
                DataRow policy = Db.QueryRow("SELECT TOP 1 policyID, PolicyStatus FROM dbo.Policy WHERE clientID = @c ORDER BY policyID DESC", Db.P("@c", ClientId));
                bool policyActive = policy != null && string.Equals(Convert.ToString(policy["PolicyStatus"]), "Active", StringComparison.OrdinalIgnoreCase);

                string status = policyActive ? "Pending" : "Rejected";
                string response = policyActive ? null :
                    "Your claim was rejected automatically because your policy is not Active. Please keep your payments up to date and contact our office.";

                int claimId;
                using (DbTx tx = new DbTx())
                {
                    claimId = tx.Insert("dbo.Claim", "ClaimID", new Dictionary<string, object>
                    {
                        { "ClientID", ClientId }, { "PolicyID", policy == null ? null : policy["policyID"] },
                        { "DeceasedType", type }, { "BeneficiaryID", beneficiaryId }, { "DeceasedName", deceasedName },
                        { "DeceasedIDNumber", deceasedId }, { "FuneralDate", funeralDate.Date },
                        { "StartTime", start }, { "EndTime", end },
                        { "Province", province }, { "City", city }, { "StreetName", street }, { "Postal_Code", postal },
                        { "DateLogged", DateTime.Now }, { "Status", status },
                        { "ResponseMessage", response }, { "ResponseDate", policyActive ? (object)null : DateTime.Now },
                        { "ResponseSeen", policyActive ? false : true }
                    });
                    tx.Execute(
                        @"INSERT INTO dbo.ClientDocument (ClientID, BeneficiaryID, FirstName, LastName, DocumentType, FileName, ContentType, FileData)
                          VALUES (@c, @b, @f, @l, 'Letter of Death', @fn, @ct, @data)",
                        Db.P("@c", ClientId), Db.P("@b", beneficiaryId), Db.P("@f", docFirst), Db.P("@l", docLast),
                        Db.P("@fn", System.IO.Path.GetFileName(fileDeathLetter.FileName)),
                        Db.P("@ct", Validator.ContentTypeFor(fileDeathLetter.FileName)),
                        new SqlParameter("@data", SqlDbType.VarBinary, -1) { Value = fileDeathLetter.FileBytes });
                    tx.Commit();
                }

                if (policyActive)
                    ShowAlert("Claim request CLM-" + claimId + " logged successfully! Status: PENDING review by Asemukele admin.");
                else
                    ShowError("Claim CLM-" + claimId + " was REJECTED automatically: " + response);

                txtClaimStreet.Text = ""; txtClaimCity.Text = ""; txtClaimProvince.Text = ""; txtClaimPostal.Text = ""; txtClaimDate.Text = "";
                ddlClaimBeneficiary.SelectedIndex = 0; ddlStartTime.SelectedIndex = 0; ddlEndTime.SelectedIndex = 0;
                LoadClaims();
            }
            catch
            {
                ShowError("Your claim could not be saved. Nothing was submitted - please try again.");
            }
        }

        public string GetClaimBadgeClass(string status)
        {
            switch ((status ?? "").ToUpperInvariant())
            {
                case "PENDING": return "badge bg-warning text-dark";
                case "APPROVED": return "badge bg-success";
                case "REJECTED": return "badge bg-danger";
                case "CLAIMED": return "badge bg-success";
                default: return "badge bg-secondary";
            }
        }
    }
}
