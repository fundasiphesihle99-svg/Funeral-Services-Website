using System;
using System.Data;
using System.Text;
using System.Web.UI;

namespace Asemukele_Funeral_Services
{
    public partial class _Default : Page
    {
        protected int FuneralsCount;
        protected int ClientCount;
        protected int YearsServing = 3;

        protected void Page_Load(object sender, EventArgs e)
        {
            try
            {
                DataTable plans = Db.GetPlans();
                rptPlans.DataSource = plans;
                rptPlans.DataBind();
                phNoPlans.Visible = plans.Rows.Count == 0;

                Db.RefreshScheduleStatuses();
                ClientCount = Db.ScalarInt("SELECT COUNT(*) FROM dbo.Client");
                FuneralsCount = Db.ScalarInt("SELECT COUNT(*) FROM dbo.Schedule WHERE Status = 'Inactive'");
            }
            catch
            {
                phNoPlans.Visible = true;
            }
        }

        protected string FormatPrice(object amount)
        {
            if (amount == null || amount == DBNull.Value) return "R0";
            decimal d = Convert.ToDecimal(amount);
            return d == Math.Floor(d) ? "R" + d.ToString("0") : "R" + d.ToString("0.00");
        }

        protected string FeatureList(object description)
        {
            string text = description == null ? "" : Convert.ToString(description);
            string[] parts = text.Replace("\r", "").Split(new[] { "\n", " - " }, StringSplitOptions.RemoveEmptyEntries);
            StringBuilder sb = new StringBuilder();
            foreach (string raw in parts)
            {
                string item = raw.Trim().TrimStart('-', ' ');
                if (item.Length == 0) continue;
                sb.Append("<li><i class=\"fa-solid fa-check text-warning me-2\"></i> ")
                  .Append(Server.HtmlEncode(item)).Append("</li>");
            }
            return sb.ToString();
        }
    }
}
