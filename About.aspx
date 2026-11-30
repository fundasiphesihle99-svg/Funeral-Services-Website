<%@ Page Title="About Us" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="About.aspx.cs" Inherits="Asemukele_Funeral_Services.About" %>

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

        .about-header {
            background: linear-gradient(rgba(17, 17, 17, 0.85), rgba(17, 17, 17, 0.95));
            padding: 60px 0 40px 0;
            border-bottom: 2px solid #DAA520;
            text-align: center;
        }

        .about-title {
            color: #DAA520 !important;
            font-size: 2.8rem;
            font-weight: 700;
        }

        .feature-card {
            background-color: #1a1a1a !important;
            border: 1px solid #333333;
            border-radius: 12px;
            padding: 25px;
            height: 100%;
            transition: transform 0.3s ease, border-color 0.3s ease;
        }

        .feature-card:hover {
            transform: translateY(-5px);
            border-color: #DAA520 !important;
        }

        .icon-circle {
            width: 65px;
            height: 65px;
            background-color: rgba(218, 165, 32, 0.15);
            border: 2px solid #DAA520;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            margin-bottom: 18px;
            color: #DAA520;
        }

        .value-badge {
            background-color: #222222;
            border-left: 4px solid #DAA520;
            padding: 12px 18px;
            margin-bottom: 12px;
            border-radius: 0 8px 8px 0;
        }

        .about-photo-frame {
            border: 3px solid #DAA520;
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 8px 25px rgba(0, 0, 0, 0.7);
        }

        .about-photo-frame img {
            width: 100%;
            height: auto;
            display: block;
        }
    </style>

    <div class="about-header">
        <div class="container">
            <h1 class="about-title mb-2">About Asemukele Funeral Service</h1>
            <p class="lead text-light mx-auto col-md-8">
                Providing dignified, compassionate, and reliable funeral management and scheduling services across Ladysmith and KwaZulu-Natal.
            </p>
        </div>
    </div>

    <div class="container py-5">
        <div class="row align-items-center g-5 py-4">
            <div class="col-lg-6">
                <h6 class="text-uppercase fw-bold" style="color: #DAA520; letter-spacing: 2px;">Our Heritage</h6>
                <h2 class="display-6 fw-bold text-white mb-4">Standing With Families in Times of Need</h2>
                <p class="text-light lh-lg fs-6 mb-3">
                    Founded with a deep commitment to serving our communities, <strong>Asemukele Funeral Service</strong> provides dignified, respectful, and culturally sensitive funeral care. We understand that losing a loved one is one of life’s most difficult moments, and we are dedicated to easing that burden.
                </p>
                <p class="text-light lh-lg fs-6 mb-4">
                    Based in <strong>Ladysmith (uMnambithi)</strong>, our dedicated personnel work tirelessly to coordinate every aspect of funeral arrangements—from transportation and mortuary care to complete policy package administration.
                </p>

                <div class="p-4 rounded-3" style="background-color: #161616; border: 1px solid #333333;">
                    <div class="value-badge mb-2">
                        <h5 class="fw-bold text-white mb-1">Dignity & Respect</h5>
                        <p class="text-muted small mb-0">Treating every family and departed loved one with high reverence and honor.</p>
                    </div>

                    <div class="value-badge mb-0">
                        <h5 class="fw-bold text-white mb-1">Seamless Reliability</h5>
                        <p class="text-muted small mb-0">Prompt, organized service scheduling to relieve families of logistical stress.</p>
                    </div>
                </div>
            </div>
            
            <div class="col-lg-6">
                <div class="about-photo-frame">
                    <img src="Images/people.jpg" alt="Asemukele Funeral Service Ceremony Support" />
                </div>
            </div>
        </div>
    </div>

    <div style="background-color: #161616;" class="py-5">
        <div class="container py-4">
            <div class="text-center mb-5">
                <h6 class="text-uppercase fw-bold" style="color: #DAA520; letter-spacing: 2px;">Comprehensive Support</h6>
                <h2 class="fw-bold display-6 text-white">Why Families Choose Asemukele</h2>
                <div class="mx-auto mt-2" style="width: 80px; height: 3px; background-color: #DAA520;"></div>
            </div>

            <div class="row g-4">
                <div class="col-md-4">
                    <div class="feature-card text-center">
                        <div class="icon-circle mx-auto">
                            <i class="fa-solid fa-shield-halved fa-2x"></i>
                        </div>
                        <h4 class="fw-bold text-white mb-3">Tailored Funeral Cover</h4>
                        <p class="text-muted small lh-lg">
                            Flexible monthly policy plans (Plan A to Plan D) designed to suit every family’s budget while securing full peace of mind.
                        </p>
                    </div>
                </div>

                <div class="col-md-4">
                    <div class="feature-card text-center">
                        <div class="icon-circle mx-auto">
                            <i class="fa-solid fa-van-shuttle fa-2x"></i>
                        </div>
                        <h4 class="fw-bold text-white mb-3">Fleet & Transportation</h4>
                        <p class="text-muted small lh-lg">
                            Dignified family cars, hearses, and transport fleet logistics managed professionally for a smooth service day.
                        </p>
                    </div>
                </div>

                <div class="col-md-4">
                    <div class="feature-card text-center">
                        <div class="icon-circle mx-auto">
                            <i class="fa-solid fa-clipboard-check fa-2x"></i>
                        </div>
                        <h4 class="fw-bold text-white mb-3">Complete Coordination</h4>
                        <p class="text-muted small lh-lg">
                            From mortuary services to venue setup (<em>Uhlelo</em>) and documentation (<em>IsitiFiketi</em>), we handle every detail.
                        </p>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <div class="container py-5 my-4">
        <div class="card p-4 p-md-5 text-center" style="background-color: #1a1a1a; border: 1px solid #DAA520; border-radius: 15px;">
            <i class="fa-solid fa-location-dot fa-3x mb-3" style="color: #DAA520;"></i>
            <h3 class="fw-bold text-white mb-2">Visit Our Offices</h3>
            <p class="text-light col-md-8 mx-auto mb-4">
                Our main branch is situated in <strong>Ladysmith (uMnambithi), KwaZulu-Natal</strong>. Our friendly team is ready to assist you with policy registrations, claims, or general inquiries.
            </p>
            <div>
                <a href="Contact.aspx" class="btn btn-lg fw-bold px-4 rounded-pill" style="background-color: #DAA520; color: #000000;">
                    <i class="fa-solid fa-envelope me-2"></i>Contact Us Today
                </a>
            </div>
        </div>
    </div>

</asp:Content>
