<%@ Page Title="Customer Dashboard" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="CustomerHome.aspx.cs" Inherits="Asemukele_Funeral_Services.Account.CustomerHome" %>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">

    <style>
        body {
            background-color: #121212 !important;
            color: #ffffff !important;
        }

        .dashboard-header {
            background: linear-gradient(135deg, #1e1e1e 0%, #000000 100%);
            border: 2px solid #DAA520;
            border-radius: 12px;
            padding: 25px 30px;
            margin-top: 20px;
            margin-bottom: 25px;
            box-shadow: 0 8px 20px rgba(218, 165, 32, 0.15);
        }

        .status-badge-active {
            background-color: #28a745;
            color: #ffffff;
            font-size: 1.85rem;
            padding: 6px 14px;
            border-radius: 20px;
            font-weight: 700;
            letter-spacing: 0.5px;
        }

        .status-badge-pending {
            background-color: #ffc107;
            color: #000000;
            font-size: 1.85rem;
            padding: 6px 14px;
            border-radius: 20px;
            font-weight: 700;
        }

        .portal-nav .nav-link {
            color: #d1d1d1 !important;
            font-weight: 600;
            border: 1px solid #333333;
            background-color: #1a1a1a;
            margin-right: 8px;
            border-radius: 8px 8px 0 0;
            padding: 12px 20px;
            transition: all 0.3s ease;
        }

        .portal-nav .nav-link.active {
            background-color: #DAA520 !important;
            color: #000000 !important;
            border-color: #DAA520 !important;
            font-weight: 800;
        }

        .portal-nav .nav-link:hover:not(.active) {
            border-color: #DAA520;
            color: #DAA520 !important;
        }

        .portal-card {
            background-color: #1a1a1a;
            border: 1px solid #DAA520;
            border-radius: 0 10px 10px 10px;
            padding: 30px;
            box-shadow: 0 10px 25px rgba(0,0,0,0.5);
            min-height: 520px;
        }

        .form-label-golden {
            color: #DAA520 !important;
            font-weight: 600;
            margin-bottom: 5px;
            font-size: 0.9rem;
        }

        .custom-input {
            background-color: #262626 !important;
            color: #ffffff !important;
            border: 1px solid #444444 !important;
            border-radius: 6px;
            padding: 10px 12px;
        }

        .custom-input:focus {
            border-color: #DAA520 !important;
            box-shadow: 0 0 8px rgba(218, 165, 32, 0.4) !important;
            outline: none;
        }

        .btn-golden {
            background-color: #DAA520 !important;
            color: #000000 !important;
            font-weight: 700;
            padding: 10px 24px;
            border-radius: 6px;
            border: none;
            transition: all 0.3s ease;
        }

        .btn-golden:hover {
            background-color: #b8860b !important;
            color: #ffffff !important;
            transform: translateY(-2px);
        }

        .step-wizard {
            display: flex;
            justify-content: space-between;
            position: relative;
            margin-bottom: 30px;
        }

        .step-wizard::before {
            content: '';
            position: absolute;
            top: 50%;
            left: 0;
            right: 0;
            height: 3px;
            background-color: #333333;
            z-index: 1;
            transform: translateY(-50%);
        }

        .step-item {
            position: relative;
            z-index: 2;
            background-color: #1a1a1a;
            padding: 0 15px;
            text-align: center;
        }

        .step-circle {
            width: 38px;
            height: 38px;
            border-radius: 50%;
            background-color: #333333;
            color: #888888;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: bold;
            margin: 0 auto 6px auto;
            border: 2px solid #444444;
        }

        .step-item.active .step-circle {
            background-color: #DAA520;
            color: #000000;
            border-color: #ffffff;
        }

        .step-item.completed .step-circle {
            background-color: #28a745;
            color: #ffffff;
            border-color: #28a745;
        }

        .step-label {
            font-size: 0.8rem;
            color: #aaaaaa;
            font-weight: 600;
        }

        .step-item.active .step-label {
            color: #DAA520;
        }

        .tracker-wrapper {
            background-color: #111111;
            border: 1px solid #333333;
            border-radius: 8px;
            padding: 20px;
            margin-top: 20px;
        }

        .table-custom {
            color: #ffffff !important;
            background-color: #111111 !important;
        }

        .table-custom th {
            background-color: #262626 !important;
            color: #DAA520 !important;
            border-bottom: 2px solid #DAA520 !important;
        }

        .table-custom td {
            border-bottom: 1px solid #333333 !important;
            vertical-align: middle;
        }
    </style>

    <div class="dashboard-header d-flex justify-content-between align-items-center flex-wrap">
        <div>
            <h2 class="fw-bold mb-1" style="color: #DAA520;">
                Welcome, <asp:Label ID="lblCustomerName" runat="server" Text=""></asp:Label>!
            </h2>
            <p class="text-white mb-0">Policy No: <strong class="text-white"><asp:Label ID="lblPolicyNo" runat="server"></asp:Label></strong> | Plan: <span class="text-white"><asp:Label ID="lblCurrentPlan" runat="server"></asp:Label></span> | Member Since: <span class="text-white"><asp:Label ID="lblMemberSince" runat="server"></asp:Label></span></p>
        </div>
        <div class="text-end mt-2 mt-md-0">
            <small class="d-block text-white mb-1"> Account Status</small>
            <asp:Label ID="lblAccountStatus" runat="server" CssClass="status-badge-active" Text="ACTIVE"></asp:Label>
        </div>
    </div>

    <asp:PlaceHolder ID="phError" runat="server" Visible="false">
        <div class="alert alert-danger alert-dismissible fade show" role="alert">
            <asp:Literal ID="litErrorMessage" runat="server"></asp:Literal>
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
    </asp:PlaceHolder>
    <asp:PlaceHolder ID="phResponses" runat="server" Visible="false">
        <div class="alert alert-info alert-dismissible fade show" role="alert">
            <strong>Message from Asemukele Funeral Services</strong><br />
            <asp:Literal ID="litResponses" runat="server"></asp:Literal>
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
    </asp:PlaceHolder>
    <asp:PlaceHolder ID="phAlert" runat="server" Visible="false">
        <div class="alert alert-success alert-dismissible fade show" role="alert">
            <asp:Literal ID="litAlertMessage" runat="server"></asp:Literal>
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
    </asp:PlaceHolder>

    <ul class="nav nav-tabs portal-nav" id="portalTab" role="tablist">
        <li class="nav-item" role="presentation">
            <button class="nav-link" id="beneficiaries-tab" onclick="setTab('beneficiaries')" data-bs-toggle="tab" data-bs-target="#beneficiaries" type="button" role="tab">Add Beneficiaries</button>
        </li>
        <li class="nav-item" role="presentation">
            <button class="nav-link" id="plan-tab" onclick="setTab('plan')" data-bs-toggle="tab" data-bs-target="#plan" type="button" role="tab">Change Plan</button>
        </li>
        <li class="nav-item" role="presentation">
            <button class="nav-link" id="payments-tab" onclick="setTab('payments')" data-bs-toggle="tab" data-bs-target="#payments" type="button" role="tab">Payment History</button>
        </li>
        <li class="nav-item" role="presentation">
            <button class="nav-link" id="payonline-tab" onclick="setTab('payonline')" data-bs-toggle="tab" data-bs-target="#payonline" type="button" role="tab">Make Payment</button>
        </li>
        <li class="nav-item" role="presentation">
            <button class="nav-link" id="claims-tab" onclick="setTab('claims')" data-bs-toggle="tab" data-bs-target="#claims" type="button" role="tab">Log a Claim</button>
        </li>
    </ul>

    <div class="tab-content portal-card mb-5" id="portalTabContent">
        <asp:HiddenField ID="hfActiveTab" runat="server" Value="beneficiaries" />

        <div class="tab-pane fade" id="beneficiaries" role="tabpanel">

            <div class="step-wizard">
                <div class="step-item <%= GetStepClass(1) %>">
                    <div class="step-circle">1</div>
                    <div class="step-label">Add Details</div>
                </div>
                <div class="step-item <%= GetStepClass(2) %>">
                    <div class="step-circle">2</div>
                    <div class="step-label">Upload ID Doc</div>
                </div>
                <div class="step-item <%= GetStepClass(3) %>">
                    <div class="step-circle">3</div>
                    <div class="step-label">Verification</div>
                </div>
            </div>

            <asp:MultiView ID="mvBeneficiary" ActiveViewIndex="0" runat="server">
                <asp:View ID="vwBenStep1" runat="server">
                    <h4 class="text-warning mb-1">Step 1: Enter Beneficiary Information</h4>
                    <p class="text-white-50 mb-3"><asp:Label ID="lblBenCount" runat="server"></asp:Label></p>
                    <div class="row g-3">
                        <div class="col-md-4">
                            <asp:Label runat="server" AssociatedControlID="txtBenName" CssClass="form-label-golden">First Name</asp:Label>
                            <asp:TextBox ID="txtBenName" runat="server" CssClass="form-control custom-input" Placeholder="Beneficiary Name" MaxLength="50"></asp:TextBox>
                        </div>
                        <div class="col-md-4">
                            <asp:Label runat="server" AssociatedControlID="txtBenSurname" CssClass="form-label-golden">Surname</asp:Label>
                            <asp:TextBox ID="txtBenSurname" runat="server" CssClass="form-control custom-input" Placeholder="Beneficiary Surname" MaxLength="50"></asp:TextBox>
                        </div>
                        <div class="col-md-4">
                            <asp:Label runat="server" AssociatedControlID="txtBenId" CssClass="form-label-golden">ID Number</asp:Label>
                            <asp:TextBox ID="txtBenId" runat="server" CssClass="form-control custom-input" MaxLength="13" Placeholder="13-Digit SA ID"></asp:TextBox>
                        </div>
                    </div>
                    <div class="mt-4">
                        <asp:Button ID="btnBenNextToUpload" runat="server" Text="Next: Upload Beneficiary ID" CssClass="btn-golden" OnClick="btnBenNextToUpload_Click" />
                    </div>
                </asp:View>

                <asp:View ID="vwBenStep2" runat="server">
                    <h4 class="text-warning mb-3">Step 2: Upload Beneficiary Verification Document</h4>
                    <p class="text-white">Please attach a clear copy of the beneficiary's National ID or Birth Certificate.</p>
                    <div class="mb-3 col-md-6">
                        <asp:Label runat="server" AssociatedControlID="fileBenId" CssClass="form-label-golden">Select Document (.pdf / .jpg / .png)</asp:Label>
                        <asp:FileUpload ID="fileBenId" runat="server" CssClass="form-control custom-input" />
                    </div>
                    <div class="mt-4">
                        <asp:Button ID="btnBenSubmitDoc" runat="server" Text="Next: Verification" CssClass="btn-golden" OnClick="btnBenSubmitDoc_Click" />
                    </div>
                </asp:View>

                <asp:View ID="vwBenStep3" runat="server">
                    <div class="text-center py-4">
                        <div class="spinner-border text-warning mb-3" role="status" style="width: 3rem; height: 3rem;">
                            <span class="visually-hidden">Verifying...</span>
                        </div>
                        <h3 class="text-success fw-bold">Beneficiary Added!</h3>
                        <p class="text-light">The beneficiary document has been verified. You can now add another beneficiary or view your beneficiaries list.</p>
                        
                        <div class="mt-4">
                            <asp:Button ID="btnAddAnotherBen" runat="server" Text="+ Add Another Beneficiary" CssClass="btn-golden me-2" OnClick="btnAddAnotherBen_Click" />
                        </div>
                    </div>
                </asp:View>
            </asp:MultiView>

            <hr class="border-secondary my-5" />
<div class="d-flex justify-content-between align-items-center mb-3 flex-wrap">
                <h5 class="text-warning mb-0">Covered Beneficiaries on Record</h5>
                
                <div class="input-group" style="max-width: 320px;">
                    <asp:TextBox ID="txtSearchBeneficiary" runat="server" CssClass="form-control custom-input" Placeholder="Search by name or ID..."></asp:TextBox>
                    <asp:Button ID="btnSearchBeneficiary" runat="server" Text="Search" CssClass="btn btn-outline-warning fw-semibold" OnClick="btnSearchBeneficiary_Click" />
                </div>
            </div>
            <asp:GridView ID="gvBeneficiaries" runat="server" CssClass="table table-custom table-hover" AutoGenerateColumns="False">
                <Columns>
                    <asp:BoundField DataField="Name" HeaderText="First Name" />
                    <asp:BoundField DataField="Surname" HeaderText="Surname" />
                    <asp:BoundField DataField="IDNumber" HeaderText="ID Number" />
                    <asp:BoundField DataField="Status" HeaderText="Status" />
                </Columns>
            </asp:GridView>
        </div>

        <div class="tab-pane fade" id="plan" role="tabpanel">
            <h4 class="text-warning mb-3">Manage & Change Funeral Cover Plan</h4>
            <p class="text-white">Your current plan: <strong class="text-warning"><asp:Label ID="lblPlanNow" runat="server"></asp:Label></strong>. Select a new plan below to change your monthly premium and benefits.</p>

            <div class="row g-3 mb-4">
                <div class="col-md-6">
                    <asp:Label runat="server" AssociatedControlID="ddlPlanSelection" CssClass="form-label-golden">Select Plan</asp:Label>
                    <asp:DropDownList ID="ddlPlanSelection" runat="server" CssClass="form-select custom-input" AutoPostBack="true" OnSelectedIndexChanged="ddlPlanSelection_SelectedIndexChanged">
                    </asp:DropDownList>
                </div>
            </div>

            <div class="card bg-dark border-warning p-3 col-md-8 mb-4">
                <h5 class="text-warning">Plan Details Preview</h5>
                <asp:Literal ID="litPlanDetails" runat="server"></asp:Literal>
            </div>

            <asp:Button ID="btnUpdatePlan" runat="server" Text="Confirm" CssClass="btn-golden" OnClick="btnUpdatePlan_Click" />
        </div>

        <div class="tab-pane fade" id="payments" role="tabpanel">
            <h4 class="text-warning mb-3">Policy Payment History</h4>
            <p class="text-white">Tracking transactions for policy <asp:Label ID="lblPolicyRef" runat="server"></asp:Label>.</p>

            <asp:GridView ID="gvPaymentHistory" runat="server" CssClass="table table-custom table-striped" AutoGenerateColumns="False" OnRowCommand="gvPaymentHistory_RowCommand">
                <Columns>
                    <asp:BoundField DataField="PaymentDate" HeaderText="Date Paid" />
                    <asp:BoundField DataField="Amount" HeaderText="Amount Paid" />
                    <asp:BoundField DataField="Method" HeaderText="Payment Method" />
                    <asp:BoundField DataField="Reference" HeaderText="Reference No." />
                    <asp:BoundField DataField="Status" HeaderText="Status" />
                
                    <asp:TemplateField HeaderText="Receipt">
                        <ItemTemplate>
                            <asp:LinkButton runat="server" CommandName="receipt" CommandArgument='<%# Eval("PaymentID") %>' Text="View Receipt" CssClass="text-warning"></asp:LinkButton>
                        </ItemTemplate>
                    </asp:TemplateField>
                </Columns>
            </asp:GridView>
            <asp:Panel ID="pnlReceiptHist" runat="server" Visible="false" CssClass="mt-4 col-md-7">
                <div id="receiptHist" style="background:#fff;color:#000;border:2px dashed #b8860b;border-radius:10px;padding:24px;">
                    <asp:Literal ID="litReceiptHist" runat="server"></asp:Literal>
                </div>
                <div class="mt-3"><button type="button" class="btn-golden" onclick="printReceipt('receiptHist')">Print Receipt</button></div>
            </asp:Panel>
        </div>

        <div class="tab-pane fade" id="payonline" role="tabpanel">
            <h4 class="text-warning mb-3">Simulated Online Payment Gate</h4>
            <p class="text-white">Pay your monthly premium securely online.</p>

            <div class="row g-3 col-md-8">
                <div class="col-md-6">
                    <asp:Label runat="server" AssociatedControlID="txtPayAmount" CssClass="form-label-golden">Payment Amount (ZAR)</asp:Label>
                    <asp:TextBox ID="txtPayAmount" runat="server" CssClass="form-control custom-input" ReadOnly="true"></asp:TextBox>
                </div>
                <div class="col-md-6">
                    <asp:Label runat="server" AssociatedControlID="ddlPayMethod" CssClass="form-label-golden">Payment Method</asp:Label>
                    <asp:DropDownList ID="ddlPayMethod" runat="server" CssClass="form-select custom-input">
                        <asp:ListItem Text="Debit / Credit Card" Value="Card" />
                        <asp:ListItem Text="Instant EFT" Value="EFT" />
                        <asp:ListItem Text="Capitec Pay" Value="Capitec" />
                    </asp:DropDownList>
                </div>

                <div class="col-md-12 mt-4">
                    <asp:Button ID="btnProcessPayment" runat="server" Text="Submit Payment" CssClass="btn-golden" OnClick="btnProcessPayment_Click" />
                </div>
            </div>
            <asp:Panel ID="pnlReceiptPay" runat="server" Visible="false" CssClass="mt-4 col-md-7">
                <div id="receiptPay" style="background:#fff;color:#000;border:2px dashed #b8860b;border-radius:10px;padding:24px;">
                    <asp:Literal ID="litReceiptPay" runat="server"></asp:Literal>
                </div>
                <div class="mt-3"><button type="button" class="btn-golden" onclick="printReceipt('receiptPay')">Print Receipt</button></div>
            </asp:Panel>
        </div>

        <div class="tab-pane fade" id="claims" role="tabpanel">
            <h4 class="text-warning mb-3">Request Funeral Service</h4>
            <p class="text-white">Fill out the form below when requesting service for a deceased covered member.</p>

            <div class="row g-3">
                <div class="col-md-6">
                    <asp:Label runat="server" AssociatedControlID="ddlClaimBeneficiary" CssClass="form-label-golden">Deceased Covered Member</asp:Label>
                    <asp:DropDownList ID="ddlClaimBeneficiary" runat="server" CssClass="form-select custom-input">
                    </asp:DropDownList>
                </div>
                <div class="col-md-6">
                    <asp:Label runat="server" AssociatedControlID="fileDeathLetter" CssClass="form-label-golden">Upload Letter Of Death (.pdf/.jpg)</asp:Label>
                    <asp:FileUpload ID="fileDeathLetter" runat="server" CssClass="form-control custom-input" />
                </div>

                <div class="col-md-6">
                    <asp:Label runat="server" AssociatedControlID="txtClaimDate" CssClass="form-label-golden">Funeral Date</asp:Label>
                    <asp:TextBox ID="txtClaimDate" runat="server" CssClass="form-control custom-input" TextMode="Date"></asp:TextBox>
                </div>
                <h5 class="text-warning mt-4 mb-2">Funeral Location Details</h5>
                <div class="col-md-6">
                    <asp:Label runat="server" AssociatedControlID="txtClaimStreet" CssClass="form-label-golden">Street Name and House No.</asp:Label>
                    <asp:TextBox ID="txtClaimStreet" runat="server" CssClass="form-control custom-input" Placeholder="123 Main Street" MaxLength="100"></asp:TextBox>
                </div>
                <div class="col-md-6">
                    <asp:Label runat="server" AssociatedControlID="txtClaimCity" CssClass="form-label-golden">City / Town</asp:Label>
                    <asp:TextBox ID="txtClaimCity" runat="server" CssClass="form-control custom-input" Text="Ladysmith"></asp:TextBox>
                </div>
                <div class="col-md-6">
                    <asp:Label runat="server" AssociatedControlID="txtClaimProvince" CssClass="form-label-golden">Province</asp:Label>
                    <asp:TextBox ID="txtClaimProvince" runat="server" CssClass="form-control custom-input" Text="KwaZulu-Natal"></asp:TextBox>
                </div>
                <div class="col-md-6">
                    <asp:Label runat="server" AssociatedControlID="txtClaimPostal" CssClass="form-label-golden">Postal Code</asp:Label>
                    <asp:TextBox ID="txtClaimPostal" runat="server" CssClass="form-control custom-input" Text="3370"></asp:TextBox>
                </div>

        
                <div class="col-md-6">
                    <asp:Label runat="server" AssociatedControlID="ddlStartTime" CssClass="form-label-golden">Start Time</asp:Label>
                    <asp:DropDownList ID="ddlStartTime" runat="server" CssClass="form-select custom-input">
                        <asp:ListItem Text="-- Select Start Time --" Value="" />
                        <asp:ListItem Text="08:00 AM" Value="08:00:00" />
                        <asp:ListItem Text="09:00 AM" Value="09:00:00" />
                        <asp:ListItem Text="10:00 AM" Value="10:00:00" />
                        <asp:ListItem Text="11:00 AM" Value="11:00:00" />
                        <asp:ListItem Text="12:00 PM" Value="12:00:00" />
                        <asp:ListItem Text="01:00 PM" Value="13:00:00" />
                        <asp:ListItem Text="02:00 PM" Value="14:00:00" />
                    </asp:DropDownList>
                </div>
                <div class="col-md-6">
                    <asp:Label runat="server" AssociatedControlID="ddlEndTime" CssClass="form-label-golden">End Time</asp:Label>
                    <asp:DropDownList ID="ddlEndTime" runat="server" CssClass="form-select custom-input">
                        <asp:ListItem Text="-- Select End Time --" Value="" />
                        <asp:ListItem Text="10:00 AM" Value="10:00:00" />
                        <asp:ListItem Text="11:00 AM" Value="11:00:00" />
                        <asp:ListItem Text="12:00 PM" Value="12:00:00" />
                        <asp:ListItem Text="01:00 PM" Value="13:00:00" />
                        <asp:ListItem Text="02:00 PM" Value="14:00:00" />
                        <asp:ListItem Text="03:00 PM" Value="15:00:00" />
                        <asp:ListItem Text="04:00 PM" Value="16:00:00" />
                    </asp:DropDownList>
                </div>

                <div class="col-md-12 mt-4">
                    <asp:Button ID="btnSubmitClaim" runat="server" Text="Submit" CssClass="btn-golden" OnClick="btnSubmitClaim_Click" />
                </div>
            </div>

            <div class="tracker-wrapper mt-5">
                <h5 class="text-warning mb-3">Live Claim Progress Tracker</h5>
                
                <div class="table-responsive">
                    <asp:GridView ID="gvClaimTracker" runat="server" CssClass="table table-custom mb-0" AutoGenerateColumns="False">
                        <Columns>
                            <asp:BoundField DataField="ClaimID" HeaderText="Claim ID" />
                            <asp:BoundField DataField="DeceasedName" HeaderText="Deceased Member" />
                            <asp:BoundField DataField="DateLogged" HeaderText="Date Logged" />
                            
                            <asp:BoundField DataField="FuneralDate" HeaderText="Funeral Date" />
                            <asp:BoundField DataField="StartTime" HeaderText="Start Time" />
                            <asp:BoundField DataField="EndTime" HeaderText="End Time" />
                            
                            <asp:BoundField DataField="Address" HeaderText="Funeral Address" />
                            <asp:TemplateField HeaderText="Progress Status">
                                <ItemTemplate>
                                    <span class='<%# GetClaimBadgeClass(Eval("Status").ToString()) %>'>
                                        <%# Eval("Status") %>
                                    </span>
                                </ItemTemplate>
                            </asp:TemplateField>
                            <asp:BoundField DataField="Response" HeaderText="Response from Asemukele" />
                        </Columns>
                    </asp:GridView>
                </div>
            </div>

        </div>

    </div>

<script type="text/javascript">
    function printReceipt(id) {
        var area = document.getElementById(id);
        if (!area) { return; }
        var w = window.open('', 'receipt', 'width=480,height=640');
        w.document.write('<html><head><title>Receipt</title></head><body style="font-family:Arial,sans-serif">' + area.innerHTML + '</body></html>');
        w.document.close();
        w.focus();
        w.print();
    }
    function setTab(name) {
        var hf = document.getElementById('<%= hfActiveTab.ClientID %>');
        if (hf) { hf.value = name; }
    }
    window.addEventListener('DOMContentLoaded', function () {
        var hf = document.getElementById('<%= hfActiveTab.ClientID %>');
        var name = (hf && hf.value) ? hf.value : 'beneficiaries';
        var btn = document.querySelector('#' + name + '-tab');
        if (btn && window.bootstrap) { new bootstrap.Tab(btn).show(); }
    });
</script>
</asp:Content>
