<%@ Page Title="Schedule Funeral" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="ScheduleDetails.aspx.cs" Inherits="Asemukele_Funeral_Services.ScheduleDetails" %>
<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
    <style>
        body {
            background-color: #0d0d0d !important;
            color: #e0e0e0 !important;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }

        .admin-header {
            background: linear-gradient(135deg, #1f1f1f 0%, #0a0a0a 100%);
            border: 1px solid #DAA520;
            border-left: 6px solid #DAA520;
            border-radius: 12px;
            padding: 24px 30px;
            margin-top: 25px;
            margin-bottom: 30px;
            box-shadow: 0 10px 30px rgba(218, 165, 32, 0.12);
        }

        .portal-nav {
            border-bottom: 2px solid #2a2a2a !important;
        }

        .portal-nav .nav-link {
            color: #a0a0a0 !important;
            font-weight: 600;
            border: 1px solid #222222 !important;
            background-color: #141414 !important;
            margin-right: 6px;
            border-radius: 8px 8px 0 0 !important;
            padding: 12px 22px;
            transition: all 0.25s ease-in-out;
        }

        .portal-nav .nav-link.active {
            background: linear-gradient(180deg, #DAA520 0%, #b8860b 100%) !important;
            color: #000000 !important;
            border-color: #DAA520 !important;
            font-weight: 800;
            box-shadow: 0 -4px 12px rgba(218, 165, 32, 0.2);
        }

        .portal-nav .nav-link:hover:not(.active) {
            border-color: #DAA520 !important;
            color: #DAA520 !important;
            background-color: #1a1a1a !important;
        }

        .portal-card {
            background-color: #141414;
            border: 1px solid #2a2a2a;
            border-top: none;
            border-radius: 0 0 12px 12px;
            padding: 35px;
            box-shadow: 0 12px 35px rgba(0, 0, 0, 0.6);
            min-height: 580px;
        }

        .form-section-card {
            background-color: #1a1a1a;
            border: 1px solid #333333;
            border-radius: 10px;
            padding: 25px;
            margin-bottom: 20px;
        }

        .form-label-dark {
            color: #b0b0b0;
            font-size: 0.88rem;
            font-weight: 600;
            margin-bottom: 6px;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .custom-input {
            background-color: #0a0a0a !important;
            color: #ffffff !important;
            border: 1px solid #333333 !important;
            border-radius: 6px !important;
            padding: 10px 14px;
            transition: border-color 0.3s ease;
        }

        .custom-input:focus {
            border-color: #DAA520 !important;
            box-shadow: 0 0 8px rgba(218, 165, 32, 0.3) !important;
            outline: none;
        }

        .table-custom {
            color: #e0e0e0 !important;
            background-color: #0f0f0f !important;
            border-radius: 8px;
            overflow: hidden;
            border: 1px solid #262626 !important;
            width: 100%;
        }

        .table-custom th {
            background-color: #1f1f1f !important;
            color: #DAA520 !important;
            border-bottom: 2px solid #DAA520 !important;
            font-weight: 700;
            padding: 14px;
            text-transform: uppercase;
            font-size: 0.85rem;
        }

        .table-custom td {
            border-bottom: 1px solid #222222 !important;
            vertical-align: middle;
            padding: 14px;
        }

        .btn-golden {
            background: linear-gradient(180deg, #DAA520 0%, #b8860b 100%);
            color: #000000;
            font-weight: 700;
            border: none;
            border-radius: 6px;
            padding: 10px 22px;
            transition: all 0.3s ease;
        }

        .btn-golden:hover {
            background: linear-gradient(180deg, #ffd700 0%, #DAA520 100%);
            color: #000000;
            box-shadow: 0 4px 15px rgba(218, 165, 32, 0.4);
        }

        .section-header-title {
            color: #DAA520;
            font-weight: 700;
            border-bottom: 1px solid #262626;
            padding-bottom: 10px;
            margin-bottom: 20px;
        }
       

          .price-input {
            background-color: #0a0a0a !important;
            color: #ffffff !important;
            border: 1px solid #333333 !important;
            border-radius: 6px !important;
            padding: 6px 10px;
            width: 130px;
        }

        .price-input:focus {
            border-color: #DAA520 !important;
            box-shadow: 0 0 8px rgba(218, 165, 32, 0.3) !important;
            outline: none;
        }
        

    </style>

    <div class="admin-header d-flex justify-content-between align-items-center flex-wrap">
        <div>
            <h2 class="fw-bold mb-1" style="color: #DAA520;">Arrange Funeral Schedule</h2>
            <p class="text-white mb-0">Claim <strong><asp:Literal ID="litClaimNo" runat="server"></asp:Literal></strong> has been approved. Complete the details below to create the schedule.</p>
        </div>
        <div class="mt-2 mt-md-0">
            <a href="Employee.aspx" class="btn btn-outline-warning">Back to Claims</a>
        </div>
    </div>

    <asp:Panel ID="pnlMsg" runat="server" Visible="false" CssClass="alert alert-danger mt-3" role="alert">
        <asp:Literal ID="litMsg" runat="server"></asp:Literal>
    </asp:Panel>

    <asp:Panel ID="pnlForm" runat="server" CssClass="portal-card mb-5 mt-3">
        <div class="form-section-card mb-3">
            <h6 class="text-warning fw-bold mb-2">Claim Summary</h6>
            <p class="text-white-50 mb-2">The funeral date, time and address were given by the client and cannot be changed here.</p>
            <asp:Literal ID="litSummary" runat="server"></asp:Literal>
        </div>

        <div class="form-section-card">
            <div class="row g-3">
                <div class="col-md-4">
                    <label class="form-label-dark">Funeral Date</label>
                    <asp:TextBox ID="txtDate" runat="server" CssClass="form-control custom-input" ReadOnly="true"></asp:TextBox>
                </div>
                <div class="col-md-4">
                    <label class="form-label-dark">Start Time</label>
                    <asp:TextBox ID="txtStart" runat="server" CssClass="form-control custom-input" ReadOnly="true"></asp:TextBox>
                </div>
                <div class="col-md-4">
                    <label class="form-label-dark">End Time</label>
                    <asp:TextBox ID="txtEnd" runat="server" CssClass="form-control custom-input" ReadOnly="true"></asp:TextBox>
                </div>
                <div class="col-md-6">
                    <label class="form-label-dark">Street Name & House No.</label>
                    <asp:TextBox ID="txtStreet" runat="server" CssClass="form-control custom-input" ReadOnly="true"></asp:TextBox>
                </div>
                <div class="col-md-6">
                    <label class="form-label-dark">City / Town</label>
                    <asp:TextBox ID="txtCity" runat="server" CssClass="form-control custom-input" ReadOnly="true"></asp:TextBox>
                </div>
                <div class="col-md-6">
                    <label class="form-label-dark">Province</label>
                    <asp:TextBox ID="txtProvince" runat="server" CssClass="form-control custom-input" ReadOnly="true"></asp:TextBox>
                </div>
                <div class="col-md-6">
                    <label class="form-label-dark">Postal Code</label>
                    <asp:TextBox ID="txtPostal" runat="server" CssClass="form-control custom-input" ReadOnly="true"></asp:TextBox>
                </div>
                <div class="col-md-4">
                    <label class="form-label-dark">Casket (editable)</label>
                    <asp:DropDownList ID="ddlCasket" runat="server" CssClass="form-select custom-input"></asp:DropDownList>
                </div>
                <div class="col-md-4">
                    <label class="form-label-dark">Transport (editable)</label>
                    <asp:DropDownList ID="ddlTransport" runat="server" CssClass="form-select custom-input"></asp:DropDownList>
                </div>
                <div class="col-md-4">
                    <label class="form-label-dark">Assign Driver (editable)</label>
                    <asp:DropDownList ID="ddlDriver" runat="server" CssClass="form-select custom-input"></asp:DropDownList>
                </div>
                <div class="col-12 text-end mt-3">
                    <asp:TextBox ID="txtRejectReason" runat="server" CssClass="form-control custom-input mb-2" Placeholder="Reason if rejecting this claim instead (optional)" MaxLength="200"></asp:TextBox>
                    <asp:Button ID="btnReject" runat="server" Text="Reject Claim Instead" CssClass="btn btn-danger me-2" OnClick="btnReject_Click" OnClientClick="return confirm('Reject this claim and notify the client?');" />
                    <asp:Button ID="btnConfirm" runat="server" Text="Confirm Schedule" CssClass="btn-golden" OnClick="btnConfirm_Click" />
                </div>
            </div>
        </div>
    </asp:Panel>
</asp:Content>
