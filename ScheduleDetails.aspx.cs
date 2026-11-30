using System;
using System.Collections.Generic;
using System.Data;
using System.Globalization;
using System.Text;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Asemukele_Funeral_Services
{
    public partial class ScheduleDetails : Page
    {
        private int ClaimId
        {
            get
            {
                int id;
                return int.TryParse(Request.QueryString["claimId"], out id) ? id : 0;
            }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!Security.Require(this, Security.RoleManager)) return;

            if (!IsPostBack)
            {
                try { LoadClaim(); }
                catch { Fail("The claim could not be loaded from the database."); }
            }
        }

        private void Fail(string message)
        {
            pnlMsg.Visible = true;
            litMsg.Text = Server.HtmlEncode(message);
        }

        private DataRow GetClaim()
        {
            return Db.QueryRow(
                @"SELECT cl.*, c.Client_Name, c.Client_Surname, t.typeName
                  FROM dbo.Claim cl
                  JOIN dbo.Client c ON c.Client_ID = cl.ClientID
                  LEFT JOIN dbo.Policy p ON p.policyID = cl.PolicyID
                  LEFT JOIN dbo.PolicyType t ON t.policyTypeID = p.policyTypeID
                  WHERE cl.ClaimID = @i", Db.P("@i", ClaimId));
        }

        private void LoadClaim()
        {
            litClaimNo.Text = "CLM-" + ClaimId;
            DataRow claim = GetClaim();
            if (claim == null) { pnlForm.Visible = false; Fail("That claim does not exist."); return; }
            if (Convert.ToString(claim["Status"]) != "Approved") { pnlForm.Visible = false; Fail("Only approved claims can be scheduled."); return; }
            if (claim["ScheduleID"] != DBNull.Value) { pnlForm.Visible = false; Fail("This claim already has a schedule (SCH-" + claim["ScheduleID"] + ")."); return; }

            StringBuilder sb = new StringBuilder();
            sb.Append("<div class='text-white'>Client: <strong>").Append(Server.HtmlEncode(claim["Client_Name"] + " " + Convert.ToString(claim["Client_Surname"]))).Append("</strong><br />")
              .Append("Deceased: <strong>").Append(Server.HtmlEncode(Convert.ToString(claim["DeceasedName"]))).Append("</strong> (").Append(claim["DeceasedType"]).Append(")<br />")
              .Append("Plan: <strong>").Append(Server.HtmlEncode(Convert.ToString(claim["typeName"]))).Append("</strong></div>");
            litSummary.Text = sb.ToString();

            txtDate.Text = Convert.ToDateTime(claim["FuneralDate"]).ToString("yyyy-MM-dd");
            txtStart.Text = ((TimeSpan)claim["StartTime"]).ToString(@"hh\:mm");
            txtEnd.Text = ((TimeSpan)claim["EndTime"]).ToString(@"hh\:mm");
            txtStreet.Text = Convert.ToString(claim["StreetName"]);
            txtCity.Text = Convert.ToString(claim["City"]);
            txtProvince.Text = Convert.ToString(claim["Province"]);
            txtPostal.Text = Convert.ToString(claim["Postal_Code"]);

            string plan = Convert.ToString(claim["typeName"]);
            DataTable caskets = Db.Query("SELECT CasketID, PolicyType, Material, Quantity FROM dbo.Casket WHERE Quantity > 0 ORDER BY CASE WHEN PolicyType = @p THEN 0 ELSE 1 END, Material", Db.P("@p", plan));
            foreach (DataRow c in caskets.Rows)
                ddlCasket.Items.Add(new ListItem(c["Material"] + " (" + c["PolicyType"] + ", " + c["Quantity"] + " in stock)", Convert.ToString(c["CasketID"])));

            DataTable transport = Db.Query("SELECT transportID, vehicleType, registrationNumber FROM dbo.Transport WHERE ISNULL(status, 'Active') <> 'Inactive' ORDER BY vehicleType, registrationNumber");
            foreach (DataRow t in transport.Rows)
                ddlTransport.Items.Add(new ListItem(t["vehicleType"] + " - " + t["registrationNumber"], Convert.ToString(t["transportID"])));

            DataTable drivers = Db.Query("SELECT EmployeeID, firstName, lastName FROM dbo.Employee WHERE jobTitle = 'Funeral Driver' AND ISNULL(Status, 'Active') <> 'Inactive' ORDER BY firstName");
            foreach (DataRow d in drivers.Rows)
                ddlDriver.Items.Add(new ListItem(d["firstName"] + " " + d["lastName"], Convert.ToString(d["EmployeeID"])));

            if (ddlCasket.Items.Count == 0) Fail("No caskets are in stock. Add stock to the Casket table first.");
            else if (ddlTransport.Items.Count == 0) Fail("No transport is available right now (vehicles on a funeral are Inactive until it is over).");
            else if (ddlDriver.Items.Count == 0) Fail("There is no available Funeral Driver. Drivers on a funeral are Inactive until it is over; register another under Register Employee if needed.");
            btnConfirm.Enabled = ddlCasket.Items.Count > 0 && ddlTransport.Items.Count > 0 && ddlDriver.Items.Count > 0;
        }

        protected void btnReject_Click(object sender, EventArgs e)
        {
            pnlMsg.Visible = false;
            try
            {
                if (!ClaimActions.Reject(ClaimId, txtRejectReason.Text))
                { Fail("This claim can no longer be rejected."); return; }
                Security.Flash("emp", "CLM-" + ClaimId + " was rejected and the client has been notified.");
                Security.Flash("empTab", "claims");
                Response.Redirect("Employee.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
            }
            catch { Fail("The claim could not be rejected. Please try again."); }
        }

        protected void btnConfirm_Click(object sender, EventArgs e)
        {
            pnlMsg.Visible = false;
            try
            {
                DataRow claim = GetClaim();
                if (claim == null || Convert.ToString(claim["Status"]) != "Approved" || claim["ScheduleID"] != DBNull.Value)
                { Fail("This claim can no longer be scheduled."); return; }

                DateTime date = Convert.ToDateTime(claim["FuneralDate"]).Date;
                TimeSpan start = (TimeSpan)claim["StartTime"], end = (TimeSpan)claim["EndTime"];
                string streetV = Convert.ToString(claim["StreetName"]), cityV = Convert.ToString(claim["City"]);
                string provinceV = Convert.ToString(claim["Province"]), postalV = Convert.ToString(claim["Postal_Code"]);
                int casketId, transportId, driverId;

                string error = Validator.First(
                    date < DateTime.Today ? "The funeral date has already passed. Please reject this claim." : null,
                    !int.TryParse(ddlCasket.SelectedValue, out casketId) ? "Select a casket." : null,
                    !int.TryParse(ddlTransport.SelectedValue, out transportId) ? "Select transport." : null,
                    !int.TryParse(ddlDriver.SelectedValue, out driverId) ? "Select a driver." : null);
                if (error != null) { Fail(error); return; }

                int.TryParse(ddlCasket.SelectedValue, out casketId);
                int.TryParse(ddlTransport.SelectedValue, out transportId);
                int.TryParse(ddlDriver.SelectedValue, out driverId);
                string shiftDate = date.ToString("yyyy-MM-dd");

                DataRow casket = Db.QueryRow("SELECT Material FROM dbo.Casket WHERE CasketID = @i", Db.P("@i", casketId));
                DataRow vehicle = Db.QueryRow("SELECT vehicleType, registrationNumber FROM dbo.Transport WHERE transportID = @i", Db.P("@i", transportId));
                DataRow driver = Db.QueryRow("SELECT firstName, lastName FROM dbo.Employee WHERE EmployeeID = @i", Db.P("@i", driverId));
                if (casket == null || vehicle == null || driver == null) { Fail("A selected item no longer exists. Reload the page."); return; }

                string transportName = vehicle["vehicleType"] + " (" + vehicle["registrationNumber"] + ")";
                string driverName = driver["firstName"] + " " + driver["lastName"];

                if (Db.ScalarInt(
                        @"SELECT COUNT(*) FROM dbo.Employee_Schedule
                          WHERE employeeID = @d AND shiftDate = @sd AND ISNULL(Status, 'Active') = 'Active'
                            AND shiftStartTime < @e AND shiftEndTime > @s",
                        Db.P("@d", driverId), Db.P("@sd", shiftDate), Db.P("@s", start), Db.P("@e", end)) > 0)
                { Fail(driverName + " is already booked at that time. Choose another driver or time."); return; }

                if (Db.ScalarInt(
                        @"SELECT COUNT(*) FROM dbo.Schedule
                          WHERE TransportName = @t AND scheduleDate = @d AND Status = 'Active' AND startTime < @e AND endTime > @s",
                        Db.P("@t", transportName), Db.P("@d", date.Date), Db.P("@s", start), Db.P("@e", end)) > 0)
                { Fail(transportName + " is already booked at that time. Choose other transport or time."); return; }

                string clientName = claim["Client_Name"] + " " + Convert.ToString(claim["Client_Surname"]);
                string beneficiaryName = Convert.ToString(claim["DeceasedType"]) == "Beneficiary" ? Convert.ToString(claim["DeceasedName"]) : null;
                string address = streetV + ", " + cityV;
                int clientId = Convert.ToInt32(claim["ClientID"]);

                using (DbTx tx = new DbTx())
                {
                    if (tx.Execute("UPDATE dbo.Casket SET Quantity = Quantity - 1 WHERE CasketID = @i AND Quantity > 0", Db.P("@i", casketId)) == 0)
                    { Fail("That casket is out of stock."); return; }

                    int scheduleId = tx.Insert("dbo.Schedule", "scheduleID", new Dictionary<string, object>
                    {
                        { "scheduleDate", date.Date }, { "startTime", start }, { "endTime", end },
                        { "Province", provinceV }, { "City", cityV },
                        { "StreetName", streetV }, { "Postal_Code", postalV },
                        { "Status", "Active" }, { "CasketName", Convert.ToString(casket["Material"]) },
                        { "TransportName", transportName },
                        { "PolicyTypeName", claim["typeName"] == DBNull.Value ? "-" : Convert.ToString(claim["typeName"]) },
                        { "ClientName", clientName }, { "BeneficiaryName", beneficiaryName }
                    });

                    tx.Insert("dbo.Employee_Schedule", "EmployeeScheduleID", new Dictionary<string, object>
                    {
                        { "employeeID", driverId }, { "scheduleID", scheduleId }, { "shiftDate", shiftDate },
                        { "shiftStartTime", start }, { "shiftEndTime", end }, { "driverName", driverName }, { "Status", "Active" }
                    });

                    string response = "Your claim CLM-" + ClaimId + " has been approved. The funeral is scheduled for " + shiftDate
                        + " from " + start.ToString(@"hh\:mm") + " to " + end.ToString(@"hh\:mm") + " at " + address
                        + ". Our driver is " + driverName + ".";
                    if (response.Length > 500) response = response.Substring(0, 500);

                    tx.Execute(
                        @"UPDATE dbo.Claim SET ScheduleID = @s, ResponseMessage = @m, ResponseDate = GETDATE(), ResponseSeen = 0 WHERE ClaimID = @i",
                        Db.P("@s", scheduleId), Db.P("@m", response), Db.P("@i", ClaimId));

                    tx.Execute("UPDATE dbo.Employee SET Status = 'Inactive' WHERE EmployeeID = @d", Db.P("@d", driverId));
                    tx.Execute("UPDATE dbo.Transport SET status = 'Inactive' WHERE transportID = @t", Db.P("@t", transportId));

                    if (Convert.ToString(claim["DeceasedType"]) == "Beneficiary" && claim["BeneficiaryID"] != DBNull.Value)
                    {
                        tx.Execute("UPDATE dbo.Beneficiary SET Status = 'Inactive' WHERE BeneficiaryID = @b", Db.P("@b", claim["BeneficiaryID"]));
                    }
                    else if (Convert.ToString(claim["DeceasedType"]) == "Client")
                    {
                        tx.Execute("UPDATE dbo.Client SET Status = 'Inactive' WHERE Client_ID = @c", Db.P("@c", clientId));
                        tx.Execute("UPDATE dbo.Beneficiary SET Status = 'Inactive' WHERE ClientID = @c", Db.P("@c", clientId));
                        tx.Execute("UPDATE dbo.Policy SET PolicyStatus = 'Inactive' WHERE clientID = @c", Db.P("@c", clientId));
                    }
                    tx.Commit();

                    Security.Flash("emp", "Schedule SCH-" + scheduleId + " created for CLM-" + ClaimId + ". The client has been notified.");
                }
                Security.Flash("empTab", "claims");
                Response.Redirect("Employee.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
            }
            catch
            {
                Fail("The schedule could not be saved. Nothing was changed - please try again.");
            }
        }
    }
}
