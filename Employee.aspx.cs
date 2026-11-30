using System;
using System.Collections.Generic;
using System.Data;
using System.Text;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Asemukele_Funeral_Services.Account
{
    public partial class Employee : Page
    {
        protected string ClientsJson = "{}";

        private bool IsAdmin { get { return Security.CurrentRole == Security.RoleAdmin; } }
        private bool IsManager { get { return Security.CurrentRole == Security.RoleManager; } }

        [Serializable]
        private class PendingEmployee
        {
            public string First, Last, Phone, Email, Job, IdNumber, Street, City, Province, Postal;
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!Security.Require(this, Security.RoleAdmin, Security.RoleManager)) return;

            litStaffName.Text = Server.HtmlEncode(Security.CurrentName) + " (" + (IsManager ? "Manager" : "Admin") + ")";
            litAccessLevel.Text = IsManager ? "MANAGER" : "ADMIN";

            liPlans.Visible = plans.Visible = IsManager;
            liStaff.Visible = staff.Visible = IsManager;
            liClaims.Visible = claims.Visible = IsManager;
            liMessages.Visible = messages.Visible = IsManager;
            liRestricted.Visible = restricted.Visible = IsManager;
            liCash.Visible = cash.Visible = IsAdmin;
            liCust.Visible = cust.Visible = IsAdmin;

            if (!IsPostBack)
            {
                hfActiveTab.Value = IsManager ? "plans" : "cash";
                txtPaymentDate.Text = DateTime.Today.ToString("yyyy-MM-dd");

                string tab = Security.TakeFlash("empTab");
                if (!string.IsNullOrEmpty(tab) && IsManager) hfActiveTab.Value = tab;
                string flash = Security.TakeFlash("emp");
                if (flash != null) ShowMessage(flash, true);

                try
                {
                    if (IsManager) { BindPlans(); BindClaims(); BindMessages(); }
                    if (IsAdmin) { LoadWalkInPlans(); BeneficiaryDrafts.Clear("WalkBens"); BindWalkBens(); }
                }
                catch { ShowMessage("Some information could not be loaded from the database.", false); }
            }

            if (IsAdmin)
            {
                try { ClientsJson = BuildClientsJson(); } catch { ClientsJson = "{}"; }
            }
        }

        private void ShowMessage(string message, bool success)
        {
            pnlMsg.Visible = true;
            pnlMsg.CssClass = success ? "alert alert-success" : "alert alert-danger";
            litMsg.Text = Server.HtmlEncode(message);
        }

        private bool Allow(params string[] roles)
        {
            foreach (string r in roles) if (r == Security.CurrentRole) return true;
            ShowMessage("You do not have access to that action.", false);
            return false;
        }

        private void BindPlans()
        {
            rptPlans.DataSource = Db.Query("SELECT policyTypeID, typeName, description, monthlyAmount FROM dbo.PolicyType ORDER BY policyTypeID");
            rptPlans.DataBind();
        }

        protected string ConfirmRemove(object planName)
        {
            return "return confirm('Are you sure you want to remove " + HttpUtility.JavaScriptStringEncode(Convert.ToString(planName)) + "? This cannot be undone.');";
        }

        private string ValidatePlan(string name, string priceText, string desc, int? ignoreId, out decimal price)
        {
            price = 0m;
            string error = Validator.First(
                Validator.Text(name, "Plan name", 2, 50),
                Validator.Money(priceText, "Monthly premium", 100000m, out price),
                Validator.Text(desc, "Plan description", 5, 4000));
            if (error != null) return error;

            int dup = ignoreId.HasValue
                ? Db.ScalarInt("SELECT COUNT(*) FROM dbo.PolicyType WHERE LOWER(typeName) = LOWER(@n) AND policyTypeID <> @i", Db.P("@n", name.Trim()), Db.P("@i", ignoreId.Value))
                : Db.ScalarInt("SELECT COUNT(*) FROM dbo.PolicyType WHERE LOWER(typeName) = LOWER(@n)", Db.P("@n", name.Trim()));
            return dup > 0 ? "A plan called \"" + name.Trim() + "\" already exists." : null;
        }

        protected void btnAddPlan_Click(object sender, EventArgs e)
        {
            hfActiveTab.Value = "plans";
            if (!Allow(Security.RoleManager)) return;
            try
            {
                decimal price;
                string error = ValidatePlan(txtNewPlanName.Text, txtNewPlanPrice.Text, txtNewPlanDesc.Text, null, out price);
                if (error != null) { ShowMessage(error, false); return; }

                Db.Insert("dbo.PolicyType", "policyTypeID", new Dictionary<string, object>
                {
                    { "typeName", txtNewPlanName.Text.Trim() }, { "description", txtNewPlanDesc.Text.Trim() }, { "monthlyAmount", price }
                });
                ShowMessage("Plan \"" + txtNewPlanName.Text.Trim() + "\" was added.", true);
                txtNewPlanName.Text = ""; txtNewPlanPrice.Text = ""; txtNewPlanDesc.Text = "";
                BindPlans();
            }
            catch { ShowMessage("The plan could not be saved. Please try again.", false); }
        }

        protected void rptPlans_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            hfActiveTab.Value = "plans";
            if (!Allow(Security.RoleManager)) return;
            int planId;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out planId)) return;

            try
            {
                if (e.CommandName == "update")
                {
                    string name = ((TextBox)e.Item.FindControl("txtPlanName")).Text;
                    string priceText = ((TextBox)e.Item.FindControl("txtPlanPrice")).Text;
                    string desc = ((TextBox)e.Item.FindControl("txtPlanDesc")).Text;
                    decimal price;
                    string error = ValidatePlan(name, priceText, desc, planId, out price);
                    if (error != null) { ShowMessage(error, false); return; }

                    using (DbTx tx = new DbTx())
                    {
                        object oldName = tx.Scalar("SELECT typeName FROM dbo.PolicyType WHERE policyTypeID = @i", Db.P("@i", planId));
                        tx.Execute("UPDATE dbo.PolicyType SET typeName = @n, description = @d, monthlyAmount = @a WHERE policyTypeID = @i",
                            Db.P("@n", name.Trim()), Db.P("@d", desc.Trim()), Db.P("@a", price), Db.P("@i", planId));
                        if (oldName != null && Convert.ToString(oldName) != name.Trim())
                            tx.Execute("UPDATE dbo.Casket SET PolicyType = @n WHERE PolicyType = @o", Db.P("@n", name.Trim()), Db.P("@o", Convert.ToString(oldName)));
                        tx.Commit();
                    }
                    ShowMessage("Plan updated: " + name.Trim() + " is now R" + price.ToString("0.00") + " / month.", true);
                }
                else if (e.CommandName == "remove")
                {
                    int inUse = Db.ScalarInt("SELECT COUNT(*) FROM dbo.Policy WHERE policyTypeID = @i", Db.P("@i", planId));
                    if (inUse > 0)
                    {
                        ShowMessage("This plan cannot be removed because " + inUse + " polic" + (inUse == 1 ? "y uses" : "ies use") + " it. Move those clients to another plan first.", false);
                        return;
                    }
                    Db.Execute("DELETE FROM dbo.PolicyType WHERE policyTypeID = @i", Db.P("@i", planId));
                    ShowMessage("The plan was removed.", true);
                }
                BindPlans();
            }
            catch { ShowMessage("The change could not be saved. Please try again.", false); }
        }

        private string BuildClientsJson()
        {
            DataTable dt = Db.Query(
                @"SELECT c.ID_Number, c.Client_Name, c.Client_Surname, p.policyID, ISNULL(p.PolicyStatus, 'None') AS PolicyStatus,
                         ISNULL(t.typeName, '-') AS typeName, ISNULL(t.monthlyAmount, 0) AS monthlyAmount
                  FROM dbo.Client c
                  OUTER APPLY (SELECT TOP 1 * FROM dbo.Policy x WHERE x.clientID = c.Client_ID ORDER BY x.policyID DESC) p
                  LEFT JOIN dbo.PolicyType t ON t.policyTypeID = p.policyTypeID");
            StringBuilder sb = new StringBuilder("{");
            bool first = true;
            foreach (DataRow r in dt.Rows)
            {
                if (!first) sb.Append(",");
                first = false;
                sb.Append("\"").Append(HttpUtility.JavaScriptStringEncode(Convert.ToString(r["ID_Number"]))).Append("\":{")
                  .Append("\"n\":\"").Append(HttpUtility.JavaScriptStringEncode(Convert.ToString(r["Client_Name"]))).Append("\",")
                  .Append("\"s\":\"").Append(HttpUtility.JavaScriptStringEncode(Convert.ToString(r["Client_Surname"]))).Append("\",")
                  .Append("\"p\":\"").Append(HttpUtility.JavaScriptStringEncode(Convert.ToString(r["policyID"]))).Append("\",")
                  .Append("\"st\":\"").Append(HttpUtility.JavaScriptStringEncode(Convert.ToString(r["PolicyStatus"]))).Append("\",")
                  .Append("\"t\":\"").Append(HttpUtility.JavaScriptStringEncode(Convert.ToString(r["typeName"]))).Append("\",")
                  .Append("\"a\":\"").Append(Convert.ToDecimal(r["monthlyAmount"]).ToString("0.00", System.Globalization.CultureInfo.InvariantCulture)).Append("\"}");
            }
            return sb.Append("}").ToString();
        }

        private void PayMessage(string text, bool success)
        {
            lblPayMsg.Visible = true;
            lblPayMsg.CssClass = (success ? "alert alert-success" : "alert alert-danger") + " d-block col-md-7";
            lblPayMsg.Text = Server.HtmlEncode(text);
        }

        protected void btnIssueReceipt_Click(object sender, EventArgs e)
        {
            hfActiveTab.Value = "cash";
            pnlReceipt.Visible = false;
            if (!Allow(Security.RoleAdmin)) return;

            string idNumber = txtIDNumber.Text.Trim();
            if (idNumber.Length == 0) { PayMessage("Enter the client's ID number first.", false); return; }
            if (ddlPaymentMethod.SelectedValue != "Cash" && ddlPaymentMethod.SelectedValue != "Debit Card") { PayMessage("Choose a payment method.", false); return; }

            try
            {
                DataRow r = Db.QueryRow(
                    @"SELECT c.Client_ID, c.Client_Name, c.Client_Surname, c.ID_Number, p.policyID, p.PolicyStatus, t.typeName, t.monthlyAmount
                      FROM dbo.Client c
                      LEFT JOIN dbo.Policy p ON p.clientID = c.Client_ID
                      LEFT JOIN dbo.PolicyType t ON t.policyTypeID = p.policyTypeID
                      WHERE c.ID_Number = @id ORDER BY p.policyID DESC", Db.P("@id", idNumber));
                if (r == null) { PayMessage("No client was found with that ID number.", false); return; }
                if (r["policyID"] == DBNull.Value || r["monthlyAmount"] == DBNull.Value) { PayMessage("This client has no policy on record.", false); return; }

                int clientId = Convert.ToInt32(r["Client_ID"]);
                decimal amount = Convert.ToDecimal(r["monthlyAmount"]);
                string method = ddlPaymentMethod.SelectedValue;

                int paymentId = Db.Insert("dbo.Payment", "PaymentID", new Dictionary<string, object>
                {
                    { "Amount", amount }, { "PaymentDate", DateTime.Today }, { "PaymentMethod", method }, { "ClientID", clientId }
                });
                Db.RefreshPolicyStatus(clientId);

                litReceipt.Text = Receipts.Build(paymentId, Security.CurrentName, null);
                pnlReceipt.Visible = true;

                PayMessage("Payment of R" + amount.ToString("0.00") + " recorded. Receipt issued below.", true);
                txtIDNumber.Text = "";
            }
            catch { PayMessage("The payment could not be recorded. Please try again.", false); }
        }

        private void Row(StringBuilder sb, string label, string value)
        {
            sb.Append("<tr><td style='padding:3px 0'><strong>").Append(Server.HtmlEncode(label)).Append("</strong></td><td style='text-align:right'>")
              .Append(Server.HtmlEncode(value)).Append("</td></tr>");
        }

        private PendingEmployee Pending
        {
            get { return Session["PendingEmployee"] as PendingEmployee; }
            set { Session["PendingEmployee"] = value; }
        }

        private static bool NeedsLogin(string job)
        {
            return job == "Administrator" || job == "Manager";
        }

        protected void btnCreateEmployee_Click(object sender, EventArgs e)
        {
            hfActiveTab.Value = "staff";
            if (!Allow(Security.RoleManager)) return;

            PendingEmployee p = new PendingEmployee
            {
                First = txtEmpFirstName.Text.Trim(), Last = txtEmpSurname.Text.Trim(), Phone = Validator.NormalPhone(txtEmpPhone.Text),
                Email = txtEmpEmail.Text.Trim(), Job = ddlJobTitle.SelectedValue, IdNumber = txtEmpID.Text.Trim(),
                Street = txtEmpStreet.Text.Trim(), City = txtEmpCity.Text.Trim(), Province = ddlEmpProvince.SelectedValue, Postal = txtEmpPostal.Text.Trim()
            };

            string error = Validator.First(
                Validator.Name(p.First, "Name"),
                Validator.Name(p.Last, "Surname"),
                Validator.Phone(txtEmpPhone.Text),
                Validator.Email(p.Email, true),
                string.IsNullOrEmpty(p.Job) ? "Select a job title." : null,
                Validator.SaId(p.IdNumber, "ID number"),
                Validator.Text(p.Street, "Street name", 3, 50),
                Validator.Text(p.City, "City", 2, 50),
                string.IsNullOrEmpty(p.Province) ? "Select a province." : null,
                Validator.Postal(p.Postal));
            if (error != null) { ShowMessage(error, false); return; }

            try
            {
                if (Db.ScalarInt("SELECT COUNT(*) FROM dbo.Employee WHERE SA_ID_Number = @i OR LOWER(email) = LOWER(@e)", Db.P("@i", p.IdNumber), Db.P("@e", p.Email)) > 0)
                { ShowMessage("This employee already exists (the ID number or email is already registered).", false); return; }

                if (NeedsLogin(p.Job))
                {
                    Pending = p;
                    litRoleName.Text = Server.HtmlEncode(p.Job);
                    txtUsername.Text = p.Email;
                    mvEmployeeRegister.SetActiveView(vwSystemCredentials);
                    pnlMsg.Visible = false;
                    return;
                }

                SaveEmployee(p, null, null);
                ShowMessage("Employee " + p.First + " " + p.Last + " (" + p.Job + ") was registered.", true);
                ClearEmployeeForm();
            }
            catch (Exception ex) { ShowMessage("The employee could not be saved. Details: " + ex.Message, false); }
        }

        private int SaveEmployee(PendingEmployee p, string userName, string passwordHash)
        {
            using (DbTx tx = new DbTx())
            {
                int id = tx.Insert("dbo.Employee", "EmployeeID", new Dictionary<string, object>
                {
                    { "firstName", p.First }, { "lastName", p.Last }, { "phoneNumber", p.Phone }, { "email", p.Email },
                    { "jobTitle", p.Job }, { "SA_ID_Number", p.IdNumber }, { "province", p.Province }, { "city", p.City },
                    { "postalCode", p.Postal }, { "street", p.Street }, { "Status", "Active" }
                });
                if (userName != null)
                {
                    tx.Insert("dbo.LOGIN", "LoginID", new Dictionary<string, object>
                    {
                        { "UserName", userName }, { "Password", passwordHash }, { "EmployeeID", id }
                    });
                }
                tx.Commit();
                return id;
            }
        }

        protected void btnFinalizeCredentials_Click(object sender, EventArgs e)
        {
            hfActiveTab.Value = "staff";
            if (!Allow(Security.RoleManager)) return;
            PendingEmployee p = Pending;
            if (p == null) { mvEmployeeRegister.SetActiveView(vwEmpDetails); ShowMessage("Your session expired. Please enter the employee again.", false); return; }

            string user = txtUsername.Text.Trim();
            string error = Validator.First(
                Validator.Text(user, "Username", 3, 50),
                user.Contains(" ") ? "Username cannot contain spaces." : null,
                Validator.Password(txtEmpPassword.Text),
                txtEmpPassword.Text != txtEmpConfirmPassword.Text ? "Passwords do not match." : null);
            if (error != null) { ShowMessage(error, false); return; }

            try
            {
                if (Db.ScalarInt("SELECT COUNT(*) FROM dbo.LOGIN WHERE LOWER(UserName) = LOWER(@u)", Db.P("@u", user)) > 0)
                { ShowMessage("That username is already taken.", false); return; }
                if (Db.ScalarInt("SELECT COUNT(*) FROM dbo.Employee WHERE SA_ID_Number = @i OR LOWER(email) = LOWER(@e)", Db.P("@i", p.IdNumber), Db.P("@e", p.Email)) > 0)
                { ShowMessage("This employee already exists.", false); mvEmployeeRegister.SetActiveView(vwEmpDetails); return; }

                SaveEmployee(p, user, Security.HashPassword(user, txtEmpPassword.Text));
                ShowMessage(p.First + " " + p.Last + " (" + p.Job + ") was registered with login \"" + user + "\".", true);
                ClearEmployeeForm();
            }
            catch (Exception ex) { ShowMessage("The employee and login could not be saved, so nothing was added. Details: " + ex.Message, false); }
        }

        protected void btnCancelCredentials_Click(object sender, EventArgs e)
        {
            hfActiveTab.Value = "staff";
            Pending = null;
            mvEmployeeRegister.SetActiveView(vwEmpDetails);
        }

        private void ClearEmployeeForm()
        {
            Pending = null;
            txtEmpFirstName.Text = ""; txtEmpSurname.Text = ""; txtEmpPhone.Text = ""; txtEmpEmail.Text = "";
            ddlJobTitle.SelectedIndex = 0; txtEmpID.Text = ""; txtEmpStreet.Text = "";
            txtEmpCity.Text = "Ladysmith"; ddlEmpProvince.SelectedIndex = 0; txtEmpPostal.Text = "3370";
            txtUsername.Text = ""; txtEmpPassword.Text = ""; txtEmpConfirmPassword.Text = "";
            mvEmployeeRegister.SetActiveView(vwEmpDetails);
        }

        private void LoadWalkInPlans()
        {
            ddlWalkPlan.Items.Clear();
            ddlWalkPlan.Items.Add(new ListItem("-- Select a Plan --", ""));
            foreach (DataRow plan in Db.GetPlans().Rows)
                ddlWalkPlan.Items.Add(new ListItem(plan["typeName"] + " - R" + Convert.ToDecimal(plan["monthlyAmount"]).ToString("0.##") + " / pm", Convert.ToString(plan["policyTypeID"])));
        }

        private void BindWalkBens()
        {
            var list = BeneficiaryDrafts.Get("WalkBens");
            rptWalkBens.DataSource = list;
            rptWalkBens.DataBind();
            lblWalkBenCount.Text = list.Count + " of " + BeneficiaryDrafts.Max + " beneficiaries added.";
        }

        protected void btnWalkAddBen_Click(object sender, EventArgs e)
        {
            hfActiveTab.Value = "cust";
            if (!Allow(Security.RoleAdmin)) return;
            try
            {
                string error = BeneficiaryDrafts.TryAdd("WalkBens", txtWalkBenFirst.Text, txtWalkBenLast.Text, txtWalkBenId.Text, fuWalkBen, txtWalkId.Text);
                if (error != null) ShowMessage(error, false);
                else { txtWalkBenFirst.Text = ""; txtWalkBenLast.Text = ""; txtWalkBenId.Text = ""; }
            }
            catch { ShowMessage("The beneficiary could not be checked. Please try again.", false); }
            BindWalkBens();
        }

        protected void rptWalkBens_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            hfActiveTab.Value = "cust";
            int index;
            if (e.CommandName == "remove" && int.TryParse(Convert.ToString(e.CommandArgument), out index))
                BeneficiaryDrafts.RemoveAt("WalkBens", index);
            BindWalkBens();
        }

        protected void btnWalkSubmit_Click(object sender, EventArgs e)
        {
            hfActiveTab.Value = "cust";
            if (!Allow(Security.RoleAdmin)) return;

            string first = txtWalkFirst.Text.Trim(), last = txtWalkLast.Text.Trim(), id = txtWalkId.Text.Trim();
            string phone = txtWalkPhone.Text.Trim(), email = txtWalkEmail.Text.Trim();
            string street = txtWalkStreet.Text.Trim(), city = txtWalkCity.Text.Trim(), postal = txtWalkPostal.Text.Trim();
            var bens = BeneficiaryDrafts.Get("WalkBens");
            int planId;

            string error = Validator.First(
                !int.TryParse(ddlWalkPlan.SelectedValue, out planId) ? "Select a funeral cover plan." : null,
                Validator.Name(first, "First name"),
                Validator.Name(last, "Surname"),
                Validator.SaId(id, "ID number"),
                Validator.Phone(phone),
                Validator.Email(email, true),
                Validator.Text(street, "Street name", 3, 50),
                Validator.Text(city, "City", 2, 50),
                string.IsNullOrEmpty(ddlWalkProvince.SelectedValue) ? "Select a province." : null,
                Validator.Postal(postal),
                Validator.Password(txtWalkPassword.Text),
                txtWalkPassword.Text != txtWalkConfirm.Text ? "Passwords do not match." : null,
                Validator.Document(fuWalkClientId, "the client's ID document"));
            if (error != null) { ShowMessage(error, false); BindWalkBens(); return; }

            foreach (BeneficiaryDraft b in bens)
                if (b.IdNumber == id) { ShowMessage("A beneficiary cannot have the same ID number as the client.", false); BindWalkBens(); return; }

            try
            {
                if (Db.ScalarInt("SELECT COUNT(*) FROM dbo.Client WHERE ID_Number = @i", Db.P("@i", id)) > 0)
                { ShowMessage("A client with this ID number is already registered.", false); return; }
                if (Db.ScalarInt("SELECT COUNT(*) FROM dbo.LOGIN WHERE LOWER(UserName) = LOWER(@u)", Db.P("@u", email)) > 0
                    || Db.ScalarInt("SELECT COUNT(*) FROM dbo.Client WHERE LOWER(Email_Address) = LOWER(@u)", Db.P("@u", email)) > 0)
                { ShowMessage("This email address is already registered.", false); return; }
                if (Db.ScalarInt("SELECT COUNT(*) FROM dbo.Beneficiary WHERE IDNumber = @i", Db.P("@i", id)) > 0)
                { ShowMessage("This ID number is already registered as a beneficiary.", false); return; }

                byte[] idBytes = fuWalkClientId.FileBytes;
                string idName = System.IO.Path.GetFileName(fuWalkClientId.FileName);
                int clientId, policyId;
                using (DbTx tx = new DbTx())
                {
                    clientId = tx.Insert("dbo.Client", "Client_ID", new Dictionary<string, object>
                    {
                        { "Client_Name", first }, { "Client_Surname", last }, { "Phone_Number", Validator.NormalPhone(phone) },
                        { "Email_Address", email }, { "ID_Number", id }, { "City", city }, { "Postal_Code", postal },
                        { "Province", ddlWalkProvince.SelectedValue }, { "Street_Name", street }, { "Status", "Active" }
                    });
                    policyId = tx.Insert("dbo.Policy", "policyID", new Dictionary<string, object>
                    {
                        { "clientID", clientId }, { "policyTypeID", planId }, { "PolicyStatus", "Waiting Period" }, { "Registration_Date", DateTime.Now }
                    });
                    tx.Insert("dbo.LOGIN", "LoginID", new Dictionary<string, object>
                    {
                        { "UserName", email }, { "Password", Security.HashPassword(email, txtWalkPassword.Text) }, { "ClientID", clientId }
                    });
                    BeneficiaryDrafts.SaveDocument(tx, clientId, null, first, last, "Client ID", idName, idBytes);
                    BeneficiaryDrafts.SaveAll(tx, clientId, bens);
                    tx.Commit();
                }

                ShowMessage("Walk-in client " + first + " " + last + " registered with " + bens.Count + " beneficiar" + (bens.Count == 1 ? "y" : "ies")
                    + " (Client ID " + clientId + ", Policy No. " + policyId + ", status Waiting Period). They can log in with their email and the password you set.", true);
                foreach (TextBox t in new[] { txtWalkFirst, txtWalkLast, txtWalkId, txtWalkPhone, txtWalkEmail, txtWalkStreet, txtWalkCity, txtWalkPostal, txtWalkBenFirst, txtWalkBenLast, txtWalkBenId })
                    t.Text = "";
                ddlWalkPlan.SelectedIndex = 0; ddlWalkProvince.SelectedIndex = 0;
                BeneficiaryDrafts.Clear("WalkBens");
                BindWalkBens();
            }
            catch { ShowMessage("The registration could not be saved. Nothing was added - please try again.", false); BindWalkBens(); }
        }

        protected string BadgeClass(string status)
        {
            switch (status)
            {
                case "Approved": return "badge bg-success";
                case "Rejected": return "badge bg-danger";
                default: return "badge bg-warning text-dark";
            }
        }

        private void AutoRejectInactive()
        {
            Db.RefreshPolicyStatus((int?)null);
            Db.Execute(
                @"UPDATE cl SET Status = 'Rejected', ResponseDate = GETDATE(), ResponseSeen = 0,
                         ResponseMessage = 'Your claim was rejected automatically because your policy is not active. Please keep your payments up to date and contact our office.'
                  FROM dbo.Claim cl
                  WHERE cl.Status = 'Pending'
                    AND NOT EXISTS (SELECT 1 FROM dbo.Policy p WHERE p.clientID = cl.ClientID AND p.PolicyStatus = 'Active')");
        }

        private void BindClaims()
        {
            Db.RefreshScheduleStatuses();
            AutoRejectInactive();
            DataTable dt = Db.Query(
                @"SELECT cl.ClaimID, cl.PolicyID, c.Client_Name + ' ' + c.Client_Surname AS ClientName, cl.DeceasedName, cl.DeceasedType,
                         CONVERT(varchar(10), cl.FuneralDate, 120) AS FuneralDate, cl.Status, cl.ScheduleID
                  FROM dbo.Claim cl JOIN dbo.Client c ON c.Client_ID = cl.ClientID
                  ORDER BY CASE WHEN cl.Status = 'Pending' THEN 0 ELSE 1 END, cl.ClaimID DESC");
            rptClaims.DataSource = dt;
            rptClaims.DataBind();
            phNoClaims.Visible = dt.Rows.Count == 0;
        }

        protected void rptClaims_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            hfActiveTab.Value = "claims";
            if (!Allow(Security.RoleManager)) return;
            int claimId;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out claimId)) return;

            try
            {
                DataRow claim = Db.QueryRow("SELECT ClientID, Status, ScheduleID FROM dbo.Claim WHERE ClaimID = @i", Db.P("@i", claimId));
                if (claim == null) return;
                string status = Convert.ToString(claim["Status"]);

                if (e.CommandName == "approve")
                {
                    if (status != "Pending") { ShowMessage("That claim has already been processed.", false); BindClaims(); return; }

                    Db.RefreshPolicyStatus(Convert.ToInt32(claim["ClientID"]));
                    int active = Db.ScalarInt("SELECT COUNT(*) FROM dbo.Policy WHERE clientID = @c AND PolicyStatus = 'Active'", Db.P("@c", claim["ClientID"]));
                    if (active == 0)
                    {
                        AutoRejectInactive();
                        ShowMessage("The client's policy is not active, so CLM-" + claimId + " was rejected automatically.", false);
                        BindClaims();
                        return;
                    }

                    Db.Execute(
                        @"UPDATE dbo.Claim SET Status = 'Approved', ResponseDate = GETDATE(), ResponseSeen = 0,
                                 ResponseMessage = 'Your claim has been approved. Our team is arranging the funeral schedule and will confirm the details shortly.'
                          WHERE ClaimID = @i AND Status = 'Pending'", Db.P("@i", claimId));
                    Response.Redirect("ScheduleDetails.aspx?claimId=" + claimId, false);
                    Context.ApplicationInstance.CompleteRequest();
                    return;
                }

                if (e.CommandName == "reject" || e.CommandName == "rejectApproved")
                {
                    bool allowed = status == "Pending" || (status == "Approved" && claim["ScheduleID"] == DBNull.Value);
                    if (!allowed) { ShowMessage("That claim can no longer be rejected.", false); BindClaims(); return; }

                    TextBox box = (TextBox)e.Item.FindControl(e.CommandName == "reject" ? "txtReason" : "txtReason2");
                    string reason = box == null ? "" : box.Text.Trim();
                    if (reason.Length > 200) reason = reason.Substring(0, 200);
                    ClaimActions.Reject(claimId, reason);
                    ShowMessage("CLM-" + claimId + " was rejected and the client has been notified.", true);
                    BindClaims();
                }
            }
            catch { ShowMessage("The claim could not be updated. Please try again.", false); }
        }

        private void BindMessages()
        {
            DataTable dt = Db.Query(
                @"SELECT MessageID, FullName, ISNULL(Email, '') AS Email, Phone, ISNULL(Subject, '(no subject)') AS Subject, Message,
                         CONVERT(varchar(16), DateSent, 120) AS DateSent, Status, ISNULL(ReplyMessage, '') AS ReplyMessage,
                         ISNULL(CONVERT(varchar(16), RepliedOn, 120), '') AS RepliedOn, ISNULL(RepliedBy, '') AS RepliedBy
                  FROM dbo.ContactMessage ORDER BY CASE WHEN Status = 'Replied' THEN 1 ELSE 0 END, MessageID DESC");
            rptMessages.DataSource = dt;
            rptMessages.DataBind();
            phNoMessages.Visible = dt.Rows.Count == 0;
        }

        protected void rptMessages_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            hfActiveTab.Value = "messages";
            if (!Allow(Security.RoleManager)) return;
            int messageId;
            if (e.CommandName != "reply" || !int.TryParse(Convert.ToString(e.CommandArgument), out messageId)) return;

            string reply = ((TextBox)e.Item.FindControl("txtReply")).Text.Trim();
            string error = Validator.Text(reply, "Reply", 3, 2000);
            if (error != null) { ShowMessage(error, false); return; }

            try
            {
                DataRow m = Db.QueryRow("SELECT FullName, Email, Subject, Message, Status FROM dbo.ContactMessage WHERE MessageID = @i", Db.P("@i", messageId));
                if (m == null) return;
                if (Convert.ToString(m["Status"]) == "Replied") { ShowMessage("That message was already answered.", false); BindMessages(); return; }

                Db.Execute("UPDATE dbo.ContactMessage SET ReplyMessage = @r, RepliedOn = GETDATE(), RepliedBy = @b, Status = 'Replied' WHERE MessageID = @i",
                    Db.P("@r", reply), Db.P("@b", Security.CurrentName), Db.P("@i", messageId));

                string email = Convert.ToString(m["Email"]);
                if (string.IsNullOrWhiteSpace(email))
                {
                    ShowMessage("Reply saved. This sender gave no email address, so please phone them to pass it on.", true);
                }
                else
                {
                    string body = "<p>Hello " + Server.HtmlEncode(Convert.ToString(m["FullName"])) + ",</p><p>" + Server.HtmlEncode(reply).Replace("\n", "<br />") + "</p>" +
                                  "<hr /><p><small>Your message: " + Server.HtmlEncode(Convert.ToString(m["Message"])) + "</small></p><p>Asemukele Funeral Services</p>";
                    bool sent = Mailer.Send(email.Trim(), "Re: " + (Convert.IsDBNull(m["Subject"]) || string.IsNullOrWhiteSpace(Convert.ToString(m["Subject"])) ? "your message" : Convert.ToString(m["Subject"])), body);
                    ShowMessage(sent ? "Reply sent to " + email.Trim() + "." : "Reply saved, but the email could not be sent. Check the Smtp settings in Web.config.", sent);
                }
                BindMessages();
            }
            catch { ShowMessage("The reply could not be saved. Please try again.", false); }
        }
    }
}
