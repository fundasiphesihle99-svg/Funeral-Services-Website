<%@ Page Title="Employee Operations Portal" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Employee.aspx.cs" Inherits="Asemukele_Funeral_Services.Account.Employee" %>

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
            <h2 class="fw-bold mb-1" style="color: #DAA520;">Staff Operations & Management</h2>
            <p class="text-white mb-0">Logged Staff Member: <strong class="text-white"><asp:Literal ID="litStaffName" runat="server"></asp:Literal></strong> | Branch: <span class="text-white">Ladysmith</span></p>
        </div>
        <div class="mt-2 mt-md-0">
            <span class="badge bg-warning text-dark px-3 py-2 fw-bold" style="font-size: 0.85rem;"><asp:Literal ID="litAccessLevel" runat="server"></asp:Literal> ACCESS</span>
        </div>
    </div>

    <ul class="nav nav-tabs portal-nav" id="empTab" role="tablist">
        <li class="nav-item" id="liPlans" runat="server">
            <button class="nav-link" id="plans-tab" data-bs-toggle="tab" data-bs-target="#plans" type="button" onclick="setTab('plans')">Plans & Pricing</button>
        </li>
        <li class="nav-item" id="liCash" runat="server">
            <button class="nav-link" id="cash-tab" data-bs-toggle="tab" data-bs-target="#cash" type="button" onclick="setTab('cash')">Log Payment</button>
        </li>
        <li class="nav-item" id="liStaff" runat="server">
            <button class="nav-link" id="staff-tab" data-bs-toggle="tab" data-bs-target="#staff" type="button" onclick="setTab('staff')">Register Employee</button>
        </li>
        <li class="nav-item" id="liCust" runat="server">
            <button class="nav-link" id="cust-tab" data-bs-toggle="tab" data-bs-target="#cust" type="button" onclick="setTab('cust')">Walk-In Registration</button>
        </li>
        <li class="nav-item" id="liClaims" runat="server">
            <button class="nav-link" id="claims-tab" data-bs-toggle="tab" data-bs-target="#claims" type="button" onclick="setTab('claims')">Claims Status</button>
        </li>
        <li class="nav-item" id="liMessages" runat="server">
            <button class="nav-link" id="messages-tab" data-bs-toggle="tab" data-bs-target="#messages" type="button" onclick="setTab('messages')">Contact Message</button>
        </li>
        <li class="nav-item" id="liRestricted" runat="server">
            <button class="nav-link" id="restricted-tab" data-bs-toggle="tab" data-bs-target="#restricted" type="button" onclick="setTab('restricted')">Dashboard</button>
        </li>
    </ul>

    <div class="tab-content portal-card mb-5" id="empTabContent">
        <asp:HiddenField ID="hfActiveTab" runat="server" Value="plans" />

        <asp:Panel ID="pnlMsg" runat="server" Visible="false" CssClass="alert alert-success" role="alert">
            <asp:Literal ID="litMsg" runat="server"></asp:Literal>
        </asp:Panel>

        <div id="plans" runat="server" ClientIDMode="Static" class="tab-pane fade" role="tabpanel">
            <h4 class="section-header-title">Manage Cover Plans and Pricing</h4>
            <div class="form-section-card">
                <h6 class="text-white mb-3 fw-bold">Add Plan</h6>
                <div class="row g-3">
                    <div class="col-md-4">
                        <label class="form-label-dark">Plan Name</label>
                        <asp:TextBox ID="txtNewPlanName" runat="server" CssClass="form-control custom-input" Placeholder="e.g. Plan E" MaxLength="50"></asp:TextBox>
                    </div>
                    <div class="col-md-4">
                        <label class="form-label-dark">Monthly Premium (R)</label>
                        <asp:TextBox ID="txtNewPlanPrice" runat="server" CssClass="form-control custom-input" Placeholder="350.00" MaxLength="10"></asp:TextBox>
                    </div>
                    <div class="col-md-4">
                        <label class="form-label-dark">Plan Description</label>
                        <asp:TextBox ID="txtNewPlanDesc" runat="server" CssClass="form-control custom-input" Placeholder="Item - Item - Item" MaxLength="4000"></asp:TextBox>
                    </div>
                    <div class="col-12 text-end mt-3">
                        <asp:Button ID="btnAddPlan" runat="server" Text="Save Plan" CssClass="btn-golden" OnClick="btnAddPlan_Click" />
                    </div>
                </div>
            </div>
            <table class="table table-custom table-hover">
                <thead>
                    <tr>
                        <th>Plan ID</th>
                        <th>Plan Name</th>
                        <th>Monthly Price</th>
                        <th>Plan Description</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody>
                    <asp:Repeater ID="rptPlans" runat="server" OnItemCommand="rptPlans_ItemCommand">
                        <ItemTemplate>
                            <tr>
                                <td><%# Eval("policyTypeID") %></td>
                                <td><asp:TextBox ID="txtPlanName" runat="server" CssClass="price-input" style="width:110px" MaxLength="50" Text='<%# Eval("typeName") %>'></asp:TextBox></td>
                                <td><asp:TextBox ID="txtPlanPrice" runat="server" CssClass="price-input" MaxLength="10" Text='<%# Convert.ToDecimal(Eval("monthlyAmount")).ToString("0.00") %>'></asp:TextBox></td>
                                <td><asp:TextBox ID="txtPlanDesc" runat="server" TextMode="MultiLine" Rows="3" CssClass="form-control custom-input" MaxLength="4000" Text='<%# Eval("description") %>'></asp:TextBox></td>
                                <td>
                                    <asp:Button ID="btnUpdatePlan" runat="server" Text="Update Plan" CommandName="update" CommandArgument='<%# Eval("policyTypeID") %>' CssClass="btn btn-sm btn-outline-warning me-1" />
                                    <asp:Button ID="btnRemovePlan" runat="server" Text="Remove Plan" CommandName="remove" CommandArgument='<%# Eval("policyTypeID") %>' CssClass="btn btn-sm btn-outline-danger"
                                        OnClientClick='<%# ConfirmRemove(Eval("typeName")) %>' />
                                </td>
                            </tr>
                        </ItemTemplate>
                    </asp:Repeater>
                </tbody>
            </table>
        </div>

        <div id="cash" runat="server" ClientIDMode="Static" class="tab-pane fade" role="tabpanel">
            <h4 class="section-header-title">Log Office Payment</h4>
            <p class="text-white">Record payment made directly in-office.</p>
            <asp:Label ID="lblPayMsg" runat="server" Visible="false" CssClass="alert d-block col-md-7"></asp:Label>
            <div class="form-section-card col-md-7">
                <div class="mb-3">
                    <label class="form-label-dark">ID Number</label>
                    <asp:TextBox ID="txtIDNumber" runat="server" CssClass="form-control custom-input" placeholder="Type or search a client ID number" autocomplete="off" list="clientIDList" MaxLength="13"></asp:TextBox>
                    <datalist id="clientIDList"></datalist>
                    <small class="text-white-50">Start typing an ID number, name, or surname and select a matching client.</small>
                </div>
                <div class="mb-3">
                    <label class="form-label-dark">Client Name</label>
                    <asp:TextBox ID="txtClientName" runat="server" ReadOnly="true" CssClass="form-control custom-input"></asp:TextBox>
                </div>
                <div class="mb-3">
                    <label class="form-label-dark">Client Last Name</label>
                    <asp:TextBox ID="txtClientLastName" runat="server" ReadOnly="true" CssClass="form-control custom-input"></asp:TextBox>
                </div>
                <div class="mb-3">
                    <label class="form-label-dark">Policy No. / Plan / Status</label>
                    <asp:TextBox ID="txtPolicyInfo" runat="server" ReadOnly="true" CssClass="form-control custom-input"></asp:TextBox>
                </div>
                <div class="mb-3">
                    <label class="form-label-dark">Amount Due (R)</label>
                    <asp:TextBox ID="txtAmount" runat="server" ReadOnly="true" CssClass="form-control custom-input"></asp:TextBox>
                </div>
                <div class="mb-3">
                    <label class="form-label-dark">Payment Date</label>
                    <asp:TextBox ID="txtPaymentDate" runat="server" ReadOnly="true" CssClass="form-control custom-input"></asp:TextBox>
                </div>
                <div class="mb-4">
                    <label class="form-label-dark">Payment Method</label>
                    <asp:DropDownList ID="ddlPaymentMethod" runat="server" CssClass="form-control custom-input">
                        <asp:ListItem Text="Cash" Value="Cash" Selected="True"></asp:ListItem>
                        <asp:ListItem Text="Debit Card" Value="Debit Card"></asp:ListItem>
                    </asp:DropDownList>
                </div>
                <asp:Button ID="btnIssueReceipt" runat="server" Text="Issue Receipt" CssClass="btn-golden w-100" OnClick="btnIssueReceipt_Click" />
            </div>

            <asp:Panel ID="pnlReceipt" runat="server" Visible="false" CssClass="mt-4 col-md-7">
                <div id="receiptArea" style="background:#fff;color:#000;border:2px dashed #b8860b;border-radius:10px;padding:24px;">
                    <asp:Literal ID="litReceipt" runat="server"></asp:Literal>
                </div>
                <div class="mt-3">
                    <button type="button" class="btn-golden" onclick="printReceipt()">Print Receipt</button>
                </div>
            </asp:Panel>
        </div>

        <div id="staff" runat="server" ClientIDMode="Static" class="tab-pane fade" role="tabpanel">
            <h4 class="section-header-title text-warning mb-3">Register New Staff Account</h4>
            <asp:MultiView ID="mvEmployeeRegister" ActiveViewIndex="0" runat="server">
                <asp:View ID="vwEmpDetails" runat="server">
                    <div class="form-section-card col-md-12">
                        <div class="row g-3">
                            <div class="col-md-6">
                                <asp:Label runat="server" AssociatedControlID="txtEmpFirstName" CssClass="form-label-golden">Name</asp:Label>
                                <asp:TextBox ID="txtEmpFirstName" runat="server" CssClass="form-control custom-input" Placeholder="Enter name" MaxLength="50"></asp:TextBox>
                            </div>
                            <div class="col-md-6">
                                <asp:Label runat="server" AssociatedControlID="txtEmpSurname" CssClass="form-label-golden">Surname</asp:Label>
                                <asp:TextBox ID="txtEmpSurname" runat="server" CssClass="form-control custom-input" Placeholder="Enter surname" MaxLength="50"></asp:TextBox>
                            </div>
                            <div class="col-md-6">
                                <asp:Label runat="server" AssociatedControlID="txtEmpPhone" CssClass="form-label-golden">Phone Number</asp:Label>
                                <asp:TextBox ID="txtEmpPhone" runat="server" CssClass="form-control custom-input" Placeholder="082 123 4567" MaxLength="15"></asp:TextBox>
                            </div>
                            <div class="col-md-6">
                                <asp:Label runat="server" AssociatedControlID="txtEmpEmail" CssClass="form-label-golden">Email Address</asp:Label>
                                <asp:TextBox ID="txtEmpEmail" runat="server" CssClass="form-control custom-input" TextMode="Email" Placeholder="employee@asemukele.co.za" MaxLength="50"></asp:TextBox>
                            </div>
                            <div class="col-md-6">
                                <asp:Label runat="server" AssociatedControlID="ddlJobTitle" CssClass="form-label-golden">Job Title</asp:Label>
                                <asp:DropDownList ID="ddlJobTitle" runat="server" CssClass="form-select custom-input">
                                    <asp:ListItem Text="-- Select Job Title --" Value="" />
                                    <asp:ListItem Text="Administrator" Value="Administrator" />
                                    <asp:ListItem Text="Manager" Value="Manager" />
                                    <asp:ListItem Text="Field Recruiter" Value="Field Recruiter" />
                                    <asp:ListItem Text="Funeral Driver" Value="Funeral Driver" />
                                </asp:DropDownList>
                            </div>
                            <div class="col-md-6">
                                <asp:Label runat="server" AssociatedControlID="txtEmpID" CssClass="form-label-golden">ID Number</asp:Label>
                                <asp:TextBox ID="txtEmpID" runat="server" CssClass="form-control custom-input" MaxLength="13" Placeholder="13-Digit SA ID"></asp:TextBox>
                            </div>
                            <div class="col-md-6">
                                <asp:Label runat="server" AssociatedControlID="txtEmpStreet" CssClass="form-label-golden">Street Name</asp:Label>
                                <asp:TextBox ID="txtEmpStreet" runat="server" CssClass="form-control custom-input" Placeholder="123 Church Street" MaxLength="50"></asp:TextBox>
                            </div>
                            <div class="col-md-6">
                                <asp:Label runat="server" AssociatedControlID="txtEmpCity" CssClass="form-label-golden">City</asp:Label>
                                <asp:TextBox ID="txtEmpCity" runat="server" CssClass="form-control custom-input" Text="Ladysmith" MaxLength="50"></asp:TextBox>
                            </div>
                            <div class="col-md-6">
                                <asp:Label runat="server" AssociatedControlID="ddlEmpProvince" CssClass="form-label-golden">Province</asp:Label>
                                <asp:DropDownList ID="ddlEmpProvince" runat="server" CssClass="form-select custom-input">
                                    <asp:ListItem Text="Select Province" Value="" />
                            <asp:ListItem Text="KwaZulu-Natal" Value="KwaZulu-Natal" />
                            <asp:ListItem Text="Gauteng" Value="Gauteng" />
                            <asp:ListItem Text="Eastern Cape" Value="Eastern Cape" />
                            <asp:ListItem Text="Western Cape" Value="Western Cape" />
                            <asp:ListItem Text="Free State" Value="Free State" />
                            <asp:ListItem Text="Limpopo" Value="Limpopo" />
                            <asp:ListItem Text="Mpumalanga" Value="Mpumalanga" />
                            <asp:ListItem Text="North West" Value="North West" />
                            <asp:ListItem Text="Northern Cape" Value="Northern Cape" />
                                </asp:DropDownList>
                            </div>
                            <div class="col-md-6">
                                <asp:Label runat="server" AssociatedControlID="txtEmpPostal" CssClass="form-label-golden">Postal Code</asp:Label>
                                <asp:TextBox ID="txtEmpPostal" runat="server" CssClass="form-control custom-input" Text="3370" MaxLength="4"></asp:TextBox>
                            </div>
                            <div class="col-12 text-end mt-4">
                                <asp:Button ID="btnCreateEmployee" runat="server" Text="Create Employee Account" CssClass="btn-golden" OnClick="btnCreateEmployee_Click" />
                            </div>
                        </div>
                    </div>
                </asp:View>
                <asp:View ID="vwSystemCredentials" runat="server">
                    <div class="form-section-card col-md-8">
                        <h5 class="text-warning mb-3"><i class="fa-solid fa-key me-2"></i>Create System Access Credentials</h5>
                        <p class="text-light fs-6">Since this role is <strong><asp:Literal ID="litRoleName" runat="server"></asp:Literal></strong>, please set up system login credentials.</p>
                        <div class="row g-3">
                            <div class="col-md-12">
                                <asp:Label runat="server" AssociatedControlID="txtUsername" CssClass="form-label-golden">Username</asp:Label>
                                <asp:TextBox ID="txtUsername" runat="server" CssClass="form-control custom-input" MaxLength="50"></asp:TextBox>
                            </div>
                            <div class="col-md-6">
                                <asp:Label runat="server" AssociatedControlID="txtEmpPassword" CssClass="form-label-golden">Password</asp:Label>
                                <asp:TextBox ID="txtEmpPassword" runat="server" CssClass="form-control custom-input" TextMode="Password" MaxLength="60"></asp:TextBox>
                            </div>
                            <div class="col-md-6">
                                <asp:Label runat="server" AssociatedControlID="txtEmpConfirmPassword" CssClass="form-label-golden">Confirm Password</asp:Label>
                                <asp:TextBox ID="txtEmpConfirmPassword" runat="server" CssClass="form-control custom-input" TextMode="Password" MaxLength="60"></asp:TextBox>
                            </div>
                            <div class="col-12 text-end mt-4">
                                <asp:Button ID="btnCancelCredentials" runat="server" Text="Back" CssClass="btn btn-outline-warning me-2" OnClick="btnCancelCredentials_Click" />
                                <asp:Button ID="btnFinalizeCredentials" runat="server" Text="Save Credentials & Complete" CssClass="btn-golden" OnClick="btnFinalizeCredentials_Click" />
                            </div>
                        </div>
                    </div>
                </asp:View>
            </asp:MultiView>
        </div>

        <div id="cust" runat="server" ClientIDMode="Static" class="tab-pane fade" role="tabpanel">
            <h4 class="section-header-title">In-Office Customer Registration</h4>
            <p class="text-white">Fill in customer and beneficiary details.</p>
            <div class="form-section-card">
                <h5 class="text-warning fw-bold mb-3">1. Primary Member</h5>
                <div class="mb-3">
                    <label class="form-label-dark">Select Funeral Cover Plan</label>
                    <asp:DropDownList ID="ddlWalkPlan" runat="server" CssClass="form-select custom-input"></asp:DropDownList>
                </div>
                <div class="row g-2 mb-3">
                    <div class="col-md-6">
                        <label class="form-label-dark">First Name</label>
                        <asp:TextBox ID="txtWalkFirst" runat="server" CssClass="form-control custom-input" Placeholder="First name" MaxLength="50"></asp:TextBox>
                    </div>
                    <div class="col-md-6">
                        <label class="form-label-dark">Surname</label>
                        <asp:TextBox ID="txtWalkLast" runat="server" CssClass="form-control custom-input" Placeholder="Surname" MaxLength="50"></asp:TextBox>
                    </div>
                </div>
                <div class="row g-2 mb-3">
                    <div class="col-md-6">
                        <label class="form-label-dark">ID Number</label>
                        <asp:TextBox ID="txtWalkId" runat="server" CssClass="form-control custom-input" Placeholder="13-digit ID Number" MaxLength="13"></asp:TextBox>
                    </div>
                    <div class="col-md-6">
                        <label class="form-label-dark">Phone Number</label>
                        <asp:TextBox ID="txtWalkPhone" runat="server" CssClass="form-control custom-input" Placeholder="081 234 5678" MaxLength="15"></asp:TextBox>
                    </div>
                </div>
                <div class="mb-3">
                    <label class="form-label-dark">Email Address (used as the customer's login)</label>
                    <asp:TextBox ID="txtWalkEmail" runat="server" CssClass="form-control custom-input" TextMode="Email" Placeholder="e.g. customer@example.com" MaxLength="50"></asp:TextBox>
                </div>
                <div class="mb-3">
                    <label class="form-label-dark">Street Name & House No.</label>
                    <asp:TextBox ID="txtWalkStreet" runat="server" CssClass="form-control custom-input" Placeholder="e.g. 123 Main Street" MaxLength="50"></asp:TextBox>
                </div>
                <div class="row g-2 mb-3">
                    <div class="col-md-4">
                        <label class="form-label-dark">City / Town</label>
                        <asp:TextBox ID="txtWalkCity" runat="server" CssClass="form-control custom-input" Placeholder="e.g. Ladysmith" MaxLength="50"></asp:TextBox>
                    </div>
                    <div class="col-md-4">
                        <label class="form-label-dark">Province</label>
                        <asp:DropDownList ID="ddlWalkProvince" runat="server" CssClass="form-select custom-input">
                            <asp:ListItem Text="Select Province" Value="" />
                            <asp:ListItem Text="KwaZulu-Natal" Value="KwaZulu-Natal" />
                            <asp:ListItem Text="Gauteng" Value="Gauteng" />
                            <asp:ListItem Text="Eastern Cape" Value="Eastern Cape" />
                            <asp:ListItem Text="Western Cape" Value="Western Cape" />
                            <asp:ListItem Text="Free State" Value="Free State" />
                            <asp:ListItem Text="Limpopo" Value="Limpopo" />
                            <asp:ListItem Text="Mpumalanga" Value="Mpumalanga" />
                            <asp:ListItem Text="North West" Value="North West" />
                            <asp:ListItem Text="Northern Cape" Value="Northern Cape" />
                        </asp:DropDownList>
                    </div>
                    <div class="col-md-4">
                        <label class="form-label-dark">Postal Code</label>
                        <asp:TextBox ID="txtWalkPostal" runat="server" CssClass="form-control custom-input" Placeholder="e.g. 3370" MaxLength="4"></asp:TextBox>
                    </div>
                </div>
                <div class="row g-2 mb-4">
                    <div class="col-md-6">
                        <label class="form-label-dark">Account Password</label>
                        <asp:TextBox ID="txtWalkPassword" runat="server" CssClass="form-control custom-input" TextMode="Password" Placeholder="Set temporary password" MaxLength="60"></asp:TextBox>
                    </div>
                    <div class="col-md-6">
                        <label class="form-label-dark">Confirm Password</label>
                        <asp:TextBox ID="txtWalkConfirm" runat="server" CssClass="form-control custom-input" TextMode="Password" Placeholder="Confirm temporary password" MaxLength="60"></asp:TextBox>
                    </div>
                </div>

                <h5 class="text-warning fw-bold mb-3 border-top border-secondary pt-3">2. Client ID Document</h5>
                <div class="mb-4">
                    <label class="form-label-dark">Upload the client's ID copy (.pdf, .jpg, .png)</label>
                    <asp:FileUpload ID="fuWalkClientId" runat="server" CssClass="form-control custom-input" />
                </div>

                <h5 class="text-warning fw-bold mb-1 border-top border-secondary pt-3">3. Beneficiaries (optional, up to 13)</h5>
                <p class="text-white-50 mb-3"><asp:Label ID="lblWalkBenCount" runat="server"></asp:Label></p>
                <div class="row g-2 mb-3">
                    <div class="col-md-6">
                        <label class="form-label-dark">Beneficiary First Name</label>
                        <asp:TextBox ID="txtWalkBenFirst" runat="server" CssClass="form-control custom-input" Placeholder="First name" MaxLength="50"></asp:TextBox>
                    </div>
                    <div class="col-md-6">
                        <label class="form-label-dark">Beneficiary Surname</label>
                        <asp:TextBox ID="txtWalkBenLast" runat="server" CssClass="form-control custom-input" Placeholder="Surname" MaxLength="50"></asp:TextBox>
                    </div>
                </div>
                <div class="row g-2 mb-3">
                    <div class="col-md-6">
                        <label class="form-label-dark">Beneficiary ID Number</label>
                        <asp:TextBox ID="txtWalkBenId" runat="server" CssClass="form-control custom-input" Placeholder="13-digit ID Number" MaxLength="13"></asp:TextBox>
                    </div>
                    <div class="col-md-6">
                        <label class="form-label-dark">Beneficiary ID document (.pdf, .jpg, .png)</label>
                        <asp:FileUpload ID="fuWalkBen" runat="server" CssClass="form-control custom-input" />
                    </div>
                </div>
                <asp:Button ID="btnWalkAddBen" runat="server" Text="Add Beneficiary" CssClass="btn btn-outline-warning mb-3" OnClick="btnWalkAddBen_Click" />
                <table class="table table-custom table-sm mb-4">
                    <asp:Repeater ID="rptWalkBens" runat="server" OnItemCommand="rptWalkBens_ItemCommand">
                        <ItemTemplate>
                            <tr>
                                <td><%# Server.HtmlEncode(Convert.ToString(Eval("FullName"))) %></td>
                                <td><%# Server.HtmlEncode(Convert.ToString(Eval("IdNumber"))) %></td>
                                <td><%# Server.HtmlEncode(Convert.ToString(Eval("DocName"))) %></td>
                                <td><asp:LinkButton runat="server" CommandName="remove" CommandArgument="<%# Container.ItemIndex %>" Text="Remove" CssClass="text-warning"></asp:LinkButton></td>
                            </tr>
                        </ItemTemplate>
                    </asp:Repeater>
                </table>
                <div class="d-flex justify-content-between align-items-center flex-wrap gap-2">
                    <asp:Button ID="btnWalkSubmit" runat="server" Text="Submit Registration" CssClass="btn-golden" OnClick="btnWalkSubmit_Click" />
                </div>
            </div>
        </div>

        <div id="claims" runat="server" ClientIDMode="Static" class="tab-pane fade" role="tabpanel">
            <h4 class="section-header-title">Process Funeral Claims</h4>
            <div class="table-responsive">
                <table class="table table-custom table-hover">
                    <thead>
                        <tr>
                            <th>Claim ID</th>
                            <th>Policy No.</th>
                            <th>Client</th>
                            <th>Deceased Member</th>
                            <th>Funeral Date</th>
                            <th>Current Status</th>
                            <th>Change Status</th>
                        </tr>
                    </thead>
                    <tbody>
                        <asp:Repeater ID="rptClaims" runat="server" OnItemCommand="rptClaims_ItemCommand">
                            <ItemTemplate>
                                <tr>
                                    <td>CLM-<%# Eval("ClaimID") %></td>
                                    <td><%# Eval("PolicyID") %></td>
                                    <td><%# Server.HtmlEncode(Convert.ToString(Eval("ClientName"))) %></td>
                                    <td><%# Server.HtmlEncode(Convert.ToString(Eval("DeceasedName"))) %> <small class="text-white-50">(<%# Eval("DeceasedType") %>)</small></td>
                                    <td><%# Eval("FuneralDate") %></td>
                                    <td><span class="<%# BadgeClass(Convert.ToString(Eval("Status"))) %>"><%# Server.HtmlEncode(Convert.ToString(Eval("Status")).ToUpper()) %></span></td>
                                    <td>
                                        <asp:PlaceHolder ID="phPending" runat="server" Visible='<%# Convert.ToString(Eval("Status")) == "Pending" %>'>
                                            <asp:TextBox ID="txtReason" runat="server" CssClass="form-control custom-input mb-1" Placeholder="Reason if rejecting (optional)" MaxLength="200"></asp:TextBox>
                                            <asp:Button ID="btnApprove" runat="server" Text="Approve" CommandName="approve" CommandArgument='<%# Eval("ClaimID") %>' CssClass="btn btn-sm btn-success me-1" />
                                            <asp:Button ID="btnReject" runat="server" Text="Reject" CommandName="reject" CommandArgument='<%# Eval("ClaimID") %>' CssClass="btn btn-sm btn-danger me-1"
                                                OnClientClick="return confirm('Reject this claim and notify the client?');" />
                                        </asp:PlaceHolder>
                                        <asp:PlaceHolder ID="phNeedsSchedule" runat="server" Visible='<%# Convert.ToString(Eval("Status")) == "Approved" && Eval("ScheduleID") == DBNull.Value %>'>
                                            <asp:TextBox ID="txtReason2" runat="server" CssClass="form-control custom-input mb-1" Placeholder="Reason if rejecting (optional)" MaxLength="200"></asp:TextBox>
                                            <a class="btn btn-sm btn-warning me-1" href="ScheduleDetails.aspx?claimId=<%# Eval("ClaimID") %>">Complete Schedule</a>
                                            <asp:Button ID="btnRejectApproved" runat="server" Text="Reject Instead" CommandName="rejectApproved" CommandArgument='<%# Eval("ClaimID") %>' CssClass="btn btn-sm btn-danger"
                                                OnClientClick="return confirm('Reject this approved claim and notify the client?');" />
                                        </asp:PlaceHolder>
                                        <asp:PlaceHolder ID="phDone" runat="server" Visible='<%# Convert.ToString(Eval("Status")) == "Rejected" || (Convert.ToString(Eval("Status")) == "Approved" && Eval("ScheduleID") != DBNull.Value) %>'>
                                            <small class="text-white-50"><%# Convert.ToString(Eval("Status")) == "Rejected" ? "Client notified" : "Scheduled (SCH-" + Eval("ScheduleID") + ")" %></small>
                                        </asp:PlaceHolder>
                                    </td>
                                </tr>
                            </ItemTemplate>
                        </asp:Repeater>
                    </tbody>
                </table>
            </div>
            <asp:PlaceHolder ID="phNoClaims" runat="server" Visible="false"><p class="text-white-50">There are no claims yet.</p></asp:PlaceHolder>
        </div>

        <div id="messages" runat="server" ClientIDMode="Static" class="tab-pane fade" role="tabpanel">
            <h4 class="section-header-title">Contact Messages</h4>
            <asp:Repeater ID="rptMessages" runat="server" OnItemCommand="rptMessages_ItemCommand">
                <ItemTemplate>
                    <div class="form-section-card mb-3">
                        <div class="d-flex justify-content-between flex-wrap">
                            <div>
                                <strong class="text-warning"><%# Server.HtmlEncode(Convert.ToString(Eval("FullName"))) %></strong>
                                <small class="text-white-50"> &middot; <%# Server.HtmlEncode(Convert.ToString(Eval("Phone"))) %> &middot; <%# Server.HtmlEncode(Convert.ToString(Eval("Email"))) %></small>
                            </div>
                            <div>
                                <small class="text-white-50"><%# Eval("DateSent") %></small>
                                <span class="badge <%# Convert.ToString(Eval("Status")) == "Replied" ? "bg-success" : "bg-warning text-dark" %> ms-2"><%# Server.HtmlEncode(Convert.ToString(Eval("Status")).ToUpper()) %></span>
                            </div>
                        </div>
                        <div class="text-white mt-2"><strong><%# Server.HtmlEncode(Convert.ToString(Eval("Subject"))) %></strong></div>
                        <div class="text-white mb-2" style="white-space:pre-wrap"><%# Server.HtmlEncode(Convert.ToString(Eval("Message"))) %></div>
                        <asp:PlaceHolder ID="phReplied" runat="server" Visible='<%# Convert.ToString(Eval("Status")) == "Replied" %>'>
                            <div class="p-2 border border-secondary rounded text-white">
                                <small class="text-white-50">Replied by <%# Server.HtmlEncode(Convert.ToString(Eval("RepliedBy"))) %> on <%# Eval("RepliedOn") %></small>
                                <div style="white-space:pre-wrap"><%# Server.HtmlEncode(Convert.ToString(Eval("ReplyMessage"))) %></div>
                            </div>
                        </asp:PlaceHolder>
                        <asp:PlaceHolder ID="phReply" runat="server" Visible='<%# Convert.ToString(Eval("Status")) != "Replied" %>'>
                            <asp:TextBox ID="txtReply" runat="server" TextMode="MultiLine" Rows="3" CssClass="form-control custom-input mb-2" Placeholder="Write your reply..." MaxLength="2000"></asp:TextBox>
                            <asp:Button ID="btnReply" runat="server" Text="Send Reply" CommandName="reply" CommandArgument='<%# Eval("MessageID") %>' CssClass="btn btn-sm btn-warning" />
                        </asp:PlaceHolder>
                    </div>
                </ItemTemplate>
            </asp:Repeater>
            <asp:PlaceHolder ID="phNoMessages" runat="server" Visible="false"><p class="text-white-50">No messages yet.</p></asp:PlaceHolder>
        </div>

        <div id="restricted" runat="server" ClientIDMode="Static" class="tab-pane fade" role="tabpanel">
            <h4 class="section-header-title">REPORTS DASHBOARD</h4>
            <iframe title="Star Schema Asemukele" width="1000" height="1000" src="https://app.powerbi.com/view?r=eyJrIjoiZGJiMmYzMGYtZGQwYy00ZTA0LTllYTEtOGJhOGU2MjJhZWNkIiwidCI6IjIyNjgyN2Q2LWE5ZDAtNDcwZC04YzE1LWIxNDZiMDE5MmQ1MSIsImMiOjh9" frameborder="0" allowFullScreen="true"></iframe>
        </div>
    </div>

    <script type="text/javascript">
// @ts-nocheck
    function setTab(tabName) {
    var hf = document.getElementById('<%= hfActiveTab.ClientID %>');
    if (hf) { hf.value = tabName; }
}

window.addEventListener('DOMContentLoaded', function () {
    var hf = document.getElementById('<%= hfActiveTab.ClientID %>');
        var name = (hf && hf.value) ? hf.value : 'plans';
        var targetTab = document.querySelector('#' + name + '-tab');
        if (targetTab && window.bootstrap) { new bootstrap.Tab(targetTab).show(); }
    });

    function printReceipt() {
        var area = document.getElementById('receiptArea');
        if (!area) { return; }
        var w = window.open('', 'receipt', 'width=480,height=640');
        w.document.write('<html><head><title>Receipt</title></head><body style="font-family:Arial,sans-serif">' + area.innerHTML + '</body></html>');
        w.document.close();
        w.focus();
        w.print();
    }

    document.addEventListener('DOMContentLoaded', function () {
        var clients <%= ClientsJson %>;
        var idBox = document.getElementById('<%= txtIDNumber.ClientID %>');
        var nameBox = document.getElementById('<%= txtClientName.ClientID %>');
        var surnameBox = document.getElementById('<%= txtClientLastName.ClientID %>');
        var amountBox = document.getElementById('<%= txtAmount.ClientID %>');
        var policyBox = document.getElementById('<%= txtPolicyInfo.ClientID %>');
        var listBox = document.getElementById('clientIDList');
        if (!idBox || !nameBox || !surnameBox || !amountBox || !listBox) { return; }

        function updateSuggestions(searchText) {
            var search = searchText.trim().toLowerCase();
            listBox.innerHTML = '';
            var shown = 0;
            Object.keys(clients).forEach(function (id) {
                if (shown >= 50) { return; }
                var c = clients[id];
                var fullName = c.n + ' ' + c.s;
                if (search === '' || id.toLowerCase().indexOf(search) >= 0 || fullName.toLowerCase().indexOf(search) >= 0) {
                    var option = document.createElement('option');
                    option.value = id;
                    option.label = fullName;
                    listBox.appendChild(option);
                    shown++;
                }
            });
        }

        function fill() {
            var c = clients[idBox.value.trim()];
            if (c) {
                nameBox.value = c.n;
                surnameBox.value = c.s;
                amountBox.value = c.a;
                if (policyBox) { policyBox.value = 'Policy ' + c.p + ' - ' + c.t + ' (' + c.st + ')'; }
            } else {
                nameBox.value = ''; surnameBox.value = ''; amountBox.value = '';
                if (policyBox) { policyBox.value = ''; }
            }
        }

        idBox.addEventListener('input', function () { updateSuggestions(idBox.value); fill(); });
        idBox.addEventListener('change', fill);
        updateSuggestions('');
        fill();
    });
    </script>
</asp:Content>
