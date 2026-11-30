using Microsoft.Owin;
using Owin;

[assembly: OwinStartupAttribute(typeof(Asemukele_Funeral_Services.Startup))]
namespace Asemukele_Funeral_Services
{
    public partial class Startup {
        public void Configuration(IAppBuilder app) {
            ConfigureAuth(app);
        }
    }
}
