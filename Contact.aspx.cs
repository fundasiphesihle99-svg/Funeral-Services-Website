using System;
using System.Web.UI;

namespace Asemukele_Funeral_Services
{
    public partial class Contact : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                pnlSuccess.Visible = false;
                pnlError.Visible = false;
            }
        }

        protected void btnSubmit_Click(object sender, EventArgs e)
        {
            pnlSuccess.Visible = false;
            pnlError.Visible = false;

            string name = txtName.Text.Trim();
            string email = txtEmail.Text.Trim();
            string phone = txtPhone.Text.Trim();
            string subject = txtSubject.Text.Trim();
            string message = txtMessage.Text.Trim();

            string error = Validator.First(
                Validator.Name(name, "Full name"),
                Validator.Email(email, false),
                Validator.Phone(phone),
                subject.Length > 150 ? "Subject is too long (max 150 characters)." : null,
                Validator.Text(message, "Message", 5, 2000));

            if (error != null)
            {
                litError.Text = Server.HtmlEncode(error);
                pnlError.Visible = true;
                return;
            }

            try
            {
                Db.Execute(
                    "INSERT INTO dbo.ContactMessage (FullName, Email, Phone, Subject, Message, DateSent, Status) " +
                    "VALUES (@n, @e, @p, @s, @m, GETDATE(), 'New')",
                    Db.P("@n", name),
                    Db.P("@e", email.Length == 0 ? null : email),
                    Db.P("@p", Validator.NormalPhone(phone)),
                    Db.P("@s", subject.Length == 0 ? null : subject),
                    Db.P("@m", message));
            }
            catch
            {
                litError.Text = "Sorry, your message could not be saved right now. Please try again or call us.";
                pnlError.Visible = true;
                return;
            }

            txtName.Text = string.Empty;
            txtEmail.Text = string.Empty;
            txtPhone.Text = string.Empty;
            txtSubject.Text = string.Empty;
            txtMessage.Text = string.Empty;
            pnlSuccess.Visible = true;
        }
    }
}
