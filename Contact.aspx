<%@ Page Title="Contact Us" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Contact.aspx.cs" Inherits="Asemukele_Funeral_Services.Contact" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <style runat="server">
        :root {
            --gold-rod: #DAA520;
            --gold-hover: #b8860b;
            --dark-black: #111111;
            --card-bg: #1a1a1a;
        }

        body {
            background-color: #111111 !important;
            color: #ffffff !important;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }

        .contact-header {
            background: linear-gradient(rgba(17, 17, 17, 0.85), rgba(17, 17, 17, 0.95));
            padding: 60px 0 40px 0;
            border-bottom: 2px solid #DAA520;
            text-align: center;
        }

        .contact-title {
            color: #DAA520 !important;
            font-size: 2.8rem;
            font-weight: 700;
        }

        .info-card {
            background-color: #1a1a1a !important;
            border: 1px solid #333333;
            border-radius: 12px;
            padding: 25px;
            height: 100%;
            transition: border-color 0.3s ease;
        }

        .info-card:hover {
            border-color: #DAA520 !important;
        }

        .icon-circle-contact {
            width: 55px;
            height: 55px;
            background-color: rgba(218, 165, 32, 0.15);
            border: 2px solid #DAA520;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            margin-bottom: 15px;
            color: #DAA520;
        }

        .form-card {
            background-color: #161616;
            border: 1px solid #333333;
            border-radius: 12px;
            padding: 35px;
        }

        .custom-input {
            background-color: #222222 !important;
            border: 1px solid #444444 !important;
            color: #ffffff !important;
            border-radius: 6px;
            padding: 12px 15px;
        }

        .custom-input:focus {
            border-color: #DAA520 !important;
            box-shadow: 0 0 8px rgba(218, 165, 32, 0.4) !important;
            outline: none;
        }

        .custom-label {
            color: #DAA520;
            font-weight: 600;
            margin-bottom: 8px;
        }

        .btn-gold {
            background-color: #DAA520;
            color: #000000;
            font-weight: 700;
            padding: 12px 30px;
            border-radius: 30px;
            border: none;
            transition: all 0.3s ease;
        }

        .btn-gold:hover {
            background-color: #b8860b;
            color: #ffffff;
        }
    </style>

    <div class="contact-header">
        <div class="container">
            <h1 class="contact-title mb-2">Contact Asemukele Funeral Service</h1>
            <p class="lead text-light mx-auto col-md-8">
                We are available to assist you with policy registration, claim processing, and general inquiries.
            </p>
        </div>
    </div>

    <div class="container py-5">
        
        <div class="row g-4 mb-5">
            <div class="col-md-4">
                <div class="info-card text-center">
                    <div class="icon-circle-contact mx-auto">
                        <i class="fa-solid fa-location-dot fa-xl"></i>
                    </div>
                    <h5 class="fw-bold text-white mb-2">Visit Our Office</h5>
                    <p class="text-light mb-0">Office No. 1</p>
                    <p class="text-light mb-0">76 Illing Road</p>
                    <p class="text-light mb-0">uMnambithi (Ladysmith)</p>
                </div>
            </div>

            <div class="col-md-4">
                <div class="info-card text-center">
                    <div class="icon-circle-contact mx-auto">
                        <i class="fa-solid fa-phone fa-xl"></i>
                    </div>
                    <h5 class="fw-bold text-white mb-2">Call Us</h5>
                    <p class="text-light mb-1">
                        <a href="tel:+27601679354" class="text-light text-decoration-none">+27 60 167 9354</a>
                    </p>
                    <p class="text-light mb-0">
                        <a href="tel:+27734940963" class="text-light text-decoration-none">+27 73 494 0963</a>
                    </p>
                </div>
            </div>

            <div class="col-md-4">
                <div class="info-card text-center">
                    <div class="icon-circle-contact mx-auto">
                        <i class="fa-solid fa-envelope fa-xl"></i>
                    </div>
                    <h5 class="fw-bold text-white mb-2">Email Support</h5>
                    <p class="text-light mb-0">
                        <a href="mailto:asemukele@outlook.com" class="text-light text-decoration-none">asemukele@outlook.com</a>
                    </p>
                    <p class="text-muted small mt-2 mb-0">Send us your queries anytime</p>
                </div>
            </div>
        </div>

        <div class="row justify-content-center">
            <div class="col-lg-10">
                <div class="form-card">
                    <h3 class="fw-bold text-white mb-1 text-center">Send Us a Message</h3>
                    <p class="text-muted text-center mb-4">Fill in the details below and our team will get back to you promptly.</p>

                    <asp:Panel ID="pnlSuccess" runat="server" CssClass="alert alert-success alert-dismissible fade show" Visible="false">
                        <i class="fa-solid fa-circle-check me-2"></i>
                        Thank you for contacting Asemukele Funeral Service. Your message has been sent successfully!
                    </asp:Panel>

                    <asp:Panel ID="pnlError" runat="server" CssClass="alert alert-danger" Visible="false">
                        <i class="fa-solid fa-circle-exclamation me-2"></i>
                        <asp:Literal ID="litError" runat="server"></asp:Literal>
                    </asp:Panel>
                    <div class="row g-3">
                        <div class="col-md-6">
                            <asp:Label ID="lblPageName" runat="server" CssClass="custom-label" Text="Full Name *"></asp:Label>
                            <asp:TextBox ID="txtName" runat="server" CssClass="form-control custom-input" Placeholder="Enter your full name" MaxLength="100"></asp:TextBox>
                        </div>

                        <div class="col-md-6">
                            <asp:Label ID="lblPageEmail" runat="server" CssClass="custom-label" Text="Email Address"></asp:Label>
                            <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control custom-input" TextMode="Email" Placeholder="e.g. name@example.com" MaxLength="100"></asp:TextBox>
                        </div>

                        <div class="col-md-6">
                            <asp:Label ID="lblPhone" runat="server" CssClass="custom-label" Text="Phone Number *"></asp:Label>
                            <asp:TextBox ID="txtPhone" runat="server" CssClass="form-control custom-input" TextMode="Phone" Placeholder="e.g. 073 000 0000" MaxLength="20"></asp:TextBox>
                        </div>

                        <div class="col-md-6">
                            <asp:Label ID="lblSubject" runat="server" CssClass="custom-label" Text="Subject"></asp:Label>
                            <asp:TextBox ID="txtSubject" runat="server" CssClass="form-control custom-input" Placeholder="e.g. Funeral Cover Inquiry / Claim" MaxLength="150"></asp:TextBox>
                        </div>

                        <div class="col-12">
                            <asp:Label ID="lblMessage" runat="server" CssClass="custom-label" Text="Message / Query *"></asp:Label>
                            <asp:TextBox ID="txtMessage" runat="server" CssClass="form-control custom-input" TextMode="MultiLine" Rows="5" Placeholder="How can we assist you?" MaxLength="2000"></asp:TextBox>
                        </div>

                        <div class="col-12 text-center mt-4">
                            <asp:Button ID="btnSubmit" runat="server" CssClass="btn-gold" Text="Submit Message" OnClick="btnSubmit_Click" />
                        </div>
                    </div>
                </div>
            </div>
        </div>

    </div>

</asp:Content>
