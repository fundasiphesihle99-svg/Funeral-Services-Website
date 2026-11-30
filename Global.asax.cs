using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Optimization;
using System.Web.Routing;
using System.Web.Security;
using System.Web.SessionState;

namespace Asemukele_Funeral_Services
{
    public class Global : HttpApplication
    {
        void Application_BeginRequest(object sender, EventArgs e)
        {
            Db.RunMaintenanceIfDue();
        }

        void Application_Start(object sender, EventArgs e)
        {
            RouteConfig.RegisterRoutes(RouteTable.Routes);
            BundleConfig.RegisterBundles(BundleTable.Bundles);
            DbSetup.EnsureSetup();

            try { Db.RunMaintenance(); } catch { }
        }
    }
}