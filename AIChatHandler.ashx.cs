using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.IO;
using System.Net;
using System.Net.Http;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading.Tasks;
using System.Web;
using System.Web.Script.Serialization;
using System.Web.SessionState;

namespace Asemukele_Funeral_Services
{
    public class AIChatHandler : HttpTaskAsyncHandler, IRequiresSessionState
    {
        private const int MaxBeneficiaries = 13;

        private static readonly HttpClient Http = new HttpClient();

        // Read from Web.config at request time (so a missing value can't crash the whole class)
        private static string OPENAI_API_KEY
        {
            get { return ConfigurationManager.AppSettings["OpenAIKey"]; }
        }

        private static string connString
        {
            get { return "Data Source=146.230.177.46;Initial Catalog=GroupWst19;User ID=GroupWst19;Password=ngjb8;TrustServerCertificate=True"; }
        }

        private static bool DebugOn
        {
            get { return ConfigurationManager.AppSettings["ChatDebug"] == "true"; }
        }

        static AIChatHandler()
        {
            ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;
        }

        // =====================================================================
        // BUSINESS RULES (no database table needed)
        // First item = keywords, second item = rule text the AI may use
        // =====================================================================
        private static readonly string[][] BusinessRules = new string[][]
        {
        new string[] { "beneficiary beneficiaries members family add maximum limit many",
            "A policy can have a maximum of 13 beneficiaries. No more can be added once the limit is reached." },
        new string[] { "waiting period natural accidental covered claim",
            "There is a 3-month waiting period for natural death. Accidental death is covered immediately from the first payment." },
        new string[] { "lapse lapsed unpaid missed payment arrears cancelled",
            "A policy lapses after 3 consecutive unpaid months." },
        new string[] { "claim passed died death certificate documents report",
            "Contact our 24/7 dispatch on 036 631 0000 or visit Office No. 1 Illing Road, Ladysmith. Bring the Death Certificate (BI-1663), certified ID of the deceased and certified ID of the main member." },
        new string[] { "pay payment eft card cash debit credit",
            "Payments are accepted by Instant EFT, debit card, credit card, or cash at the Ladysmith branch." },
        new string[] { "office address hours open phone contact location branch",
            "Office No. 1 Illing Road, Ladysmith, KZN 3370. Phone 036 631 0000. Mon-Fri 08:00-16:30, Sat 08:00-12:00. Serving Ladysmith, Estcourt, Bergville, Newcastle and Dundee." }
        };

        private static string GetMatchingRules(string lowerMsg)
        {
            var scored = new List<KeyValuePair<int, string>>();
            foreach (string[] rule in BusinessRules)
            {
                int score = 0;
                foreach (string kw in rule[0].Split(' '))
                {
                    if (kw.Length > 2 && lowerMsg.Contains(kw)) score++;
                }
                if (score > 0) scored.Add(new KeyValuePair<int, string>(score, rule[1]));
            }
            scored.Sort((a, b) => b.Key.CompareTo(a.Key));

            string result = "";
            for (int i = 0; i < scored.Count && i < 3; i++)
            {
                result += "[RULE]: " + scored[i].Value + " ";
            }
            return result;
        }

        // =====================================================================
        // ENTRY POINT: wrapper so errors show in the chat while debugging
        // =====================================================================
        public override async Task ProcessRequestAsync(HttpContext context)
        {
            try
            {
                await ProcessInner(context);
            }
            catch (Exception ex)
            {
                context.Response.ContentType = "application/json";
                context.Response.StatusCode = 200;
                string msg = DebugOn
                    ? "ERROR: " + ex.GetType().Name + ": " + ex.Message
                    : "Sorry, something went wrong. Please call 036 631 0000.";
                context.Response.Write(new JavaScriptSerializer().Serialize(new { reply = msg }));
            }
        }

        private async Task ProcessInner(HttpContext context)
        {
            context.Response.ContentType = "application/json";

            // ---- Read the message ----
            string userMessage = "";
            using (var reader = new StreamReader(context.Request.InputStream))
            {
                string body = await reader.ReadToEndAsync();
                if (!string.IsNullOrWhiteSpace(body))
                {
                    var json = new JavaScriptSerializer().Deserialize<Dictionary<string, object>>(body);
                    if (json != null && json.ContainsKey("message") && json["message"] != null)
                    {
                        userMessage = json["message"].ToString().Trim();
                    }
                }
            }

            if (string.IsNullOrEmpty(userMessage))
            {
                context.Response.Write("{\"reply\":\"Please ask a question regarding our funeral services.\"}");
                return;
            }

            string lowerMsg = userMessage.ToLower();
            string liveDatabaseContext = "";

            // Business rules first (works even if the database fails)
            liveDatabaseContext += GetMatchingRules(lowerMsg);

            // Logged-in client comes from the session, NOT from a number typed in the chat (POPIA)
            int clientID = 0;
            if (context.Session != null && context.Session["ClientID"] != null)
            {
                clientID = Convert.ToInt32(context.Session["ClientID"]);
            }

            // =====================================================================
            // DATABASE RETRIEVAL
            // =====================================================================
            try
            {
                using (SqlConnection con = new SqlConnection(connString))
                {
                    await con.OpenAsync();

                    // ---------------------------------------------------------
                    // SCENARIO 1: LOGGED-IN CLIENT'S POLICY & BENEFICIARIES
                    // ---------------------------------------------------------
                    bool asksPersonal = lowerMsg.Contains("my ") || lowerMsg.Contains("policy") || lowerMsg.Contains("status")
                                        || lowerMsg.Contains("beneficiar") || lowerMsg.Contains("member") || lowerMsg.Contains("active");

                    if (clientID > 0 && asksPersonal)
                    {
                        string clientQuery = @"SELECT c.Client_Name, c.Client_Surname, p.PolicyStatus, pt.typeName, pt.monthlyAmount, p.Registration_Date
                                           FROM [dbo].[client] c
                                           INNER JOIN [dbo].[Policy] p ON c.Client_ID = p.clientID
                                           INNER JOIN [dbo].[PolicyType] pt ON p.policyTypeID = pt.policyTypeID
                                           WHERE c.Client_ID = @CID";

                        using (SqlCommand cmd = new SqlCommand(clientQuery, con))
                        {
                            cmd.Parameters.AddWithValue("@CID", clientID);
                            using (SqlDataReader dr = await cmd.ExecuteReaderAsync())
                            {
                                if (await dr.ReadAsync())
                                {
                                    liveDatabaseContext += string.Format(
                                        "[YOUR POLICY]: {0} {1}, Plan: {2} (R{3:F2}/mo), Policy Status: {4}, Member Since: {5:yyyy-MM-dd}. ",
                                        dr["Client_Name"], dr["Client_Surname"], dr["typeName"],
                                        Convert.ToDecimal(dr["monthlyAmount"]), dr["PolicyStatus"],
                                        Convert.ToDateTime(dr["Registration_Date"]));
                                }
                            }
                        }

                        string benQuery = "SELECT FirstName, LastName FROM [dbo].[Beneficiary] WHERE ClientID = @CID AND Status = 'Active'";
                        using (SqlCommand bCmd = new SqlCommand(benQuery, con))
                        {
                            bCmd.Parameters.AddWithValue("@CID", clientID);
                            using (SqlDataReader bDr = await bCmd.ExecuteReaderAsync())
                            {
                                int count = 0;
                                var names = new List<string>();
                                while (await bDr.ReadAsync())
                                {
                                    count++;
                                    names.Add(bDr["FirstName"] + " " + bDr["LastName"]);
                                }
                                liveDatabaseContext += string.Format(
                                    "[YOUR BENEFICIARIES]: {0} of {1} used, {2} slots remaining. Names: {3}. ",
                                    count, MaxBeneficiaries, Math.Max(0, MaxBeneficiaries - count),
                                    names.Count > 0 ? string.Join(", ", names) : "none");
                            }
                        }
                    }
                    else if (clientID == 0 && (lowerMsg.Contains("my policy") || lowerMsg.Contains("my status")
                             || lowerMsg.Contains("my beneficiar") || lowerMsg.Contains("am i covered")))
                    {
                        liveDatabaseContext += "[NOTE]: The user is NOT logged in. Give no personal details. Tell them to log in to the Customer Portal or call 036 631 0000. ";
                    }

                    // ---------------------------------------------------------
                    // SCENARIO 2: PLANS, PRICING & CASKETS
                    // ---------------------------------------------------------
                    if (lowerMsg.Contains("plan") || lowerMsg.Contains("price") || lowerMsg.Contains("cost")
                        || lowerMsg.Contains("package") || lowerMsg.Contains("casket") || lowerMsg.Contains("cheap")
                        || lowerMsg.Contains("expensive") || lowerMsg.Contains("cover"))
                    {
                        string planQuery = "SELECT typeName, monthlyAmount, description FROM [dbo].[PolicyType] ORDER BY monthlyAmount ASC";
                        using (SqlCommand cmd = new SqlCommand(planQuery, con))
                        using (SqlDataReader dr = await cmd.ExecuteReaderAsync())
                        {
                            liveDatabaseContext += "[LIVE POLICY TIERS & CASKETS]: ";
                            while (await dr.ReadAsync())
                            {
                                liveDatabaseContext += string.Format("{0} costs R{1:F2}/month ({2}). ",
                                    dr["typeName"], Convert.ToDecimal(dr["monthlyAmount"]), dr["description"]);
                            }
                        }
                    }

                    // ---------------------------------------------------------
                    // SCENARIO 3: UPCOMING FUNERAL SCHEDULES
                    // ---------------------------------------------------------
                    if (lowerMsg.Contains("schedule") || lowerMsg.Contains("funeral") || lowerMsg.Contains("burial")
                        || lowerMsg.Contains("weekend") || lowerMsg.Contains("upcoming") || lowerMsg.Contains("next"))
                    {
                        string schedQuery = @"SELECT TOP 3 scheduleDate, startTime, City, CasketName, TransportName
                                          FROM [dbo].[Schedule]
                                          WHERE Status = 'Active'
                                          ORDER BY scheduleDate ASC, startTime ASC";

                        using (SqlCommand cmd = new SqlCommand(schedQuery, con))
                        using (SqlDataReader dr = await cmd.ExecuteReaderAsync())
                        {
                            liveDatabaseContext += "[UPCOMING SCHEDULED FUNERALS]: ";
                            bool hasRows = false;
                            while (await dr.ReadAsync())
                            {
                                hasRows = true;
                                liveDatabaseContext += string.Format("On {0:yyyy-MM-dd} at {1} in {2} ({3}, Vehicle: {4}). ",
                                    Convert.ToDateTime(dr["scheduleDate"]), dr["startTime"], dr["City"],
                                    dr["CasketName"], dr["TransportName"]);
                            }
                            if (!hasRows) liveDatabaseContext += "No upcoming public burials in the immediate queue. ";
                        }
                    }

                    // ---------------------------------------------------------
                    // SCENARIO 4: FLEET & TRANSPORT
                    // ---------------------------------------------------------
                    if (lowerMsg.Contains("hearse") || lowerMsg.Contains("fleet") || lowerMsg.Contains("transport")
                        || lowerMsg.Contains("vehicle") || Regex.IsMatch(lowerMsg, @"\bcars?\b"))
                    {
                        string fleetQuery = "SELECT vehicleType, registrationNumber, capacity, status FROM [dbo].[Transport]";
                        using (SqlCommand cmd = new SqlCommand(fleetQuery, con))
                        using (SqlDataReader dr = await cmd.ExecuteReaderAsync())
                        {
                            liveDatabaseContext += "[LIVE TRANSPORT FLEET]: ";
                            while (await dr.ReadAsync())
                            {
                                liveDatabaseContext += string.Format("{0} (Capacity: {1} people, Status: {2}). ",
                                    dr["vehicleType"], dr["capacity"], dr["status"]);
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                // Only show database errors while debugging, never to customers
                if (DebugOn)
                {
                    liveDatabaseContext += "[Database diagnostic note: " + ex.Message + "] ";
                }
            }

            // ---- Debug shortcut: type "debug: your question" to see what the AI would receive ----
            if (DebugOn && lowerMsg.StartsWith("debug:"))
            {
                context.Response.Write(new JavaScriptSerializer().Serialize(new { reply = "CONTEXT: " + liveDatabaseContext }));
                return;
            }

            string aiReply = await CallOpenAIWithContext(userMessage, liveDatabaseContext);
            context.Response.Write(new JavaScriptSerializer().Serialize(new { reply = aiReply }));
        }

        // =====================================================================
        // SEND QUESTION + CONTEXT TO OPENAI
        // =====================================================================
        private async Task<string> CallOpenAIWithContext(string userQuestion, string liveDbContext)
        {
            string key = OPENAI_API_KEY;
            if (string.IsNullOrEmpty(key) || key.StartsWith("PUT-"))
            {
                return "The assistant is not configured yet. Please contact our office on 036 631 0000.";
            }

            string systemPrompt =
                "You are the warm, dignified and professional AI Assistant for 'Asemukele Funeral Services' in Ladysmith, KwaZulu-Natal. " +
                "Company Profile & Rules: " +
                "Branch Office: Office No. 1 Illing Road, Ladysmith, KZN, 3370. Phone: 036 631 0000. Serving Ladysmith, Estcourt, Bergville, Newcastle, and Dundee. " +
                "Hours: Mon-Fri 08:00-16:30, Sat 08:00-12:00. " +
                "Underwriting: Maximum 13 beneficiaries per policy. 3-month waiting period for natural death; accidental death is covered immediately from first payment. Policies lapse after 3 unpaid consecutive months. " +
                "Claims: When a loved one passes away, express gentle condolences first. Advise the family to contact our 24/7 dispatch at 036 631 0000 or visit 1 Illing Road with: Death Certificate (BI-1663), Certified ID of Deceased, Certified ID of Main Member. " +
                "Payments: Instant EFT, Debit Card, Credit Card, or Cash at the Ladysmith branch. " +
                "POPIA: Never give personal policy details unless they appear under [YOUR POLICY] or [YOUR BENEFICIARIES] below. If the user is not logged in, politely advise them to log into the Customer Portal or call 036 631 0000. " +
                "Live information retrieved right now: " + (string.IsNullOrEmpty(liveDbContext) ? "(none found)" : liveDbContext) + " " +
                "Answer ONLY from the company rules above and the live information. If the answer is not there, say you do not have that information and refer the person to 036 631 0000. " +
                "Never invent prices, dates or policy details. Keep answers short, clear and respectful.";

            var payload = new
            {
                model = "openai/gpt-oss-120b",
                messages = new object[]
                {
                new { role = "system", content = systemPrompt },
                new { role = "user", content = userQuestion }
                },
                temperature = 0.2,
                max_tokens = 400
            };

            var serializer = new JavaScriptSerializer();
            var req = new HttpRequestMessage(HttpMethod.Post, "https://api.groq.com/openai/v1/chat/completions");

            req.Headers.Add("Authorization", "Bearer " + key);
            req.Content = new StringContent(serializer.Serialize(payload), Encoding.UTF8, "application/json");

            HttpResponseMessage response = await Http.SendAsync(req);
            string resBody = await response.Content.ReadAsStringAsync();

            if (response.IsSuccessStatusCode)
            {
                var resJson = serializer.Deserialize<Dictionary<string, object>>(resBody);
                var choices = (System.Collections.ArrayList)resJson["choices"];
                var first = (Dictionary<string, object>)choices[0];
                var msg = (Dictionary<string, object>)first["message"];
                return msg["content"].ToString();
            }

            if (DebugOn)
            {
                return "OPENAI ERROR " + (int)response.StatusCode + ": " + resBody;
            }
            return "Please contact our Ladysmith office at Office No. 1 Illing Road (036 631 0000) for personal assistance.";
        }

        public override bool IsReusable
        {
            get { return false; }
        }
    }
}