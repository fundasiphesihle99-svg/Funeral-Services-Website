<%@ Page Title="Home Page" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="Asemukele_Funeral_Services._Default" %>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">

    <style>
        :root {
            --gold-rod: #DAA520;
            --gold-hover: #b8860b;
            --dark-black: #111111;
            --card-bg: #1a1a1a;
        }

        body {
            background-color: var(--dark-black);
            color: #ffffff;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }

        .hero-banner {
            position: relative;
            min-height: 85vh;
            background: linear-gradient(rgba(17, 17, 17, 0.75), rgba(17, 17, 17, 0.85)), 
                        url('Images/hero-candles.jpg') no-repeat center center/cover;
            display: flex;
            align-items: center;
            justify-content: center;
            text-align: center;
            border-bottom: 3px solid var(--gold-rod);
        }

        .animate-top-down {
            animation: slideDown 1.2s ease-out forwards;
        }

        @keyframes slideDown {
            0% {
                opacity: 0;
                transform: translateY(-60px);
            }
            100% {
                opacity: 1;
                transform: translateY(0);
            }
        }

        .hero-title {
            color: var(--gold-rod);
            font-size: 3.5rem;
            font-weight: 700;
            letter-spacing: 1.5px;
            text-shadow: 2px 2px 8px rgba(0, 0, 0, 0.8);
        }

        .btn-gold {
            background-color: var(--gold-rod);
            color: #000000;
            font-weight: 700;
            padding: 12px 32px;
            border-radius: 30px;
            border: none;
            transition: all 0.3s ease;
            text-decoration: none;
            display: inline-block;
        }

        .btn-gold:hover {
            background-color: var(--gold-hover);
            color: #ffffff;
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(218, 165, 32, 0.4);
        }

        .pricing-section {
            padding: 80px 0;
            background-color: #161616;
        }

        .package-card {
            background-color: var(--card-bg);
            border: 1px solid #333333;
            border-top: 4px solid var(--gold-rod);
            border-radius: 12px;
            transition: transform 0.3s ease, box-shadow 0.3s ease;
        }

        .package-card:hover {
            transform: translateY(-8px);
            box-shadow: 0 10px 25px rgba(218, 165, 32, 0.25);
            border-color: var(--gold-rod);
        }

        .price-tag {
            font-size: 2.5rem;
            font-weight: 800;
            color: var(--gold-rod);
        }

        .price-period {
            font-size: 0.9rem;
            color: #aaaaaa;
        }

        .milestone-section {
            background: linear-gradient(135deg, #1f1f1f 0%, #000000 100%);
            border-top: 2px solid #DAA520;
            border-bottom: 2px solid #DAA520;
            padding: 70px 20px;
            text-align: center;
            color: #ffffff;
        }

        .milestone-tagline {
            color: #DAA520;
            font-size: 1.2rem;
            margin-bottom: 8px;
        }

        .milestone-title {
            font-size: clamp(2rem, 5vw, 3.2rem);
            font-weight: 900;
            text-transform: uppercase;
            margin-bottom: 50px;
        }

        .milestone-item i {
            font-size: 2.4rem;
            color: #DAA520;
            margin-bottom: 15px;
        }

        .milestone-number {
            font-size: clamp(1.7rem, 2.6vw, 2.6rem);
            font-weight: 900;
            line-height: 1.1;
            white-space: nowrap;
        }

        .milestone-label {
            font-size: 1.1rem;
            color: #d1d1d1;
        }

        .milestone-slider {
            position: relative;
            height: 480px;
            border: 2px solid #DAA520;
            border-radius: 12px;
            overflow: hidden;
            background: #000000;
            box-shadow: 0 10px 30px rgba(218, 165, 32, 0.2);
        }

        .milestone-slider .slide {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            object-fit: contain;
            opacity: 0;
            transition: opacity 1s ease-in-out;
        }

        .milestone-slider .slide.active {
            opacity: 1;
        }

        .slider-dots {
            position: absolute;
            bottom: 12px;
            left: 0;
            right: 0;
            text-align: center;
        }

        .slider-dots span {
            display: inline-block;
            width: 10px;
            height: 10px;
            margin: 0 4px;
            border-radius: 50%;
            background: rgba(255, 255, 255, 0.4);
        }

        .slider-dots span.active {
            background: #DAA520;
        }
    </style>

    <div class="hero-banner">
        <div class="container">
            <div class="animate-top-down">
                <h1 class="hero-title mb-3">Blessed Comfort in Mourning</h1>
                <p class="lead text-light col-md-8 mx-auto mb-4 fs-4">
                    Providing dignified, compassionate, and reliable funeral cover for you and your loved ones in Ladysmith and across KwaZulu-Natal.
                </p>
                <a href="Account/Register.aspx" class="btn btn-gold btn-lg shadow-sm">
                    <i class="fa-solid fa-file-signature me-2"></i>Register Now
                </a>
            </div>
        </div>
    </div>

    <div class="pricing-section">
        <div class="container">
            <div class="text-center mb-5">
                <h6 class="text-uppercase fw-bold" style="color: var(--gold-rod); letter-spacing: 2px;">Funeral Cover Options</h6>
                <h2 class="fw-bold display-6 text-white">Asemukele Policy Packages</h2>
                <div class="mx-auto mt-2" style="width: 80px; height: 3px; background-color: var(--gold-rod);"></div>
            </div>

            <div class="row g-4">
                <asp:Repeater ID="rptPlans" runat="server">
                    <ItemTemplate>
                        <div class="col-lg-3 col-md-6">
                            <div class="package-card p-4 text-center h-100 d-flex flex-column justify-content-between" <%# Container.ItemIndex == 1 ? "style=\"border-top-color: #ffffff;\"" : "" %>>
                                <div>
                                    <h4 class="fw-bold text-white mb-2"><%# Server.HtmlEncode(Convert.ToString(Eval("typeName")).ToUpper()) %></h4>
                                    <div class="my-3">
                                        <span class="price-tag"><%# FormatPrice(Eval("monthlyAmount")) %></span>
                                        <span class="price-period">/ month</span>
                                    </div>
                                    <hr class="border-secondary mb-4" />
                                    <ul class="list-unstyled text-start text-light small lh-lg">
                                        <%# FeatureList(Eval("description")) %>
                                    </ul>
                                </div>
                                <div class="mt-4">
                                    <a href="Account/Register.aspx?plan=<%# Server.UrlEncode(Convert.ToString(Eval("typeName"))) %>" class="btn <%# Container.ItemIndex == 1 ? "btn-gold" : "btn-outline-warning" %> w-100 rounded-pill fw-semibold">Select Plan</a>
                                </div>
                            </div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
                <asp:PlaceHolder ID="phNoPlans" runat="server" Visible="false">
                    <p class="text-center text-light">Our cover plans will be listed here shortly. Please contact us for the latest packages.</p>
                </asp:PlaceHolder>
            </div>
        </div>
    </div>

    <section class="milestone-section" id="milestoneSection">
        <div class="container">
            <p class="milestone-tagline">Numbers don't lie!</p>
            <h2 class="milestone-title">The Milestone</h2>

            <div class="row g-5 align-items-center">

                <div class="col-12 col-lg-6">
                    <div class="row g-3">
                        <div class="col-4 milestone-item">
                            <i class="fa-solid fa-flag"></i>
                            <div class="milestone-number" data-target="<%= FuneralsCount %>"></div>
                            <div class="milestone-label">Funerals Conducted/families served</div>
                        </div>
                        <div class="col-4 milestone-item">
                            <i class="fa-solid fa-users"></i>
                            <div class="milestone-number" data-target="<%= ClientCount %>"></div>
                            <div class="milestone-label">Clients and still counting</div>
                        </div>
                        <div class="col-4 milestone-item">
                            <i class="fa-solid fa-award"></i>
                            <div class="milestone-number" data-target="<%= YearsServing %>"></div>
                            <div class="milestone-label">Years</div>
                        </div>
                    </div>
                </div>

                <div class="col-12 col-lg-6">
                    <div class="milestone-slider" id="milestoneSlider">
                        <img src="Images/new-branch.jpg" class="slide active" alt="Asemukele new branch" />
                        <img src="Images/celebration_years.jpg"class="slide" alt="3 years of dignified service" />
                        <img src="Images/cask.jpg" class="slide" alt="" />
                        <img src="Images/image4.jpg" class="slide" alt="" />
                        <img src="Images/image5.jpg" class="slide" alt="" />
                        <div class="slider-dots"></div>
                    </div>
                </div>

            </div>
        </div>
    </section>

    <script type="text/javascript">
document.addEventListener('DOMContentLoaded', function () {
    var section = document.getElementById('milestoneSection');
    if (!section) { return; }

    var counters = section.querySelectorAll('.milestone-number');
    var duration = 2000;
    var started = false;

    function showFinal(el) {
        var target = parseInt(el.getAttribute('data-target') || '0', 10);
        el.textContent = target.toLocaleString('en-US');
    }

    function animateCounter(el) {
        var target = parseInt(el.getAttribute('data-target') || '0', 10);
        var startTime = 0;

        function step(timestamp) {
            if (!startTime) { startTime = timestamp; }
            var progress = Math.min((timestamp - startTime) / duration, 1);
            var eased = 1 - Math.pow(1 - progress, 3);
            el.textContent = Math.floor(eased * target).toLocaleString('en-US');
            if (progress < 1) {
                requestAnimationFrame(step);
            } else {
                showFinal(el);
            }
        }
        requestAnimationFrame(step);
    }

    function startAll() {
        if (started) { return; }
        started = true;
        for (var i = 0; i < counters.length; i++) { animateCounter(counters[i]); }
    }

    if ('IntersectionObserver' in window) {
        var observer = new IntersectionObserver(function (entries, obs) {
            if (entries[0].isIntersecting) {
                startAll();
                obs.disconnect();
            }
        }, { threshold: 0.15 });
        observer.observe(section);
    } else {
        for (var j = 0; j < counters.length; j++) { showFinal(counters[j]); }
    }
});
</script>

    <script type="text/javascript">
document.addEventListener('DOMContentLoaded', function () {
    var slider = document.getElementById('milestoneSlider');
    if (!slider) { return; }

    var slides = slider.querySelectorAll('.slide');
    var dotsBox = slider.querySelector('.slider-dots');
    var interval = 4000;
    var current = 0;

    for (var i = 0; i < slides.length; i++) {
        var dot = document.createElement('span');
        if (i === 0) { dot.className = 'active'; }
        dotsBox.appendChild(dot);
    }
    var dots = dotsBox.querySelectorAll('span');

    function show(index) {
        slides[current].classList.remove('active');
        dots[current].classList.remove('active');
        current = index;
        slides[current].classList.add('active');
        dots[current].classList.add('active');
    }

    setInterval(function () {
        show((current + 1) % slides.length);
    }, interval);
});
    </script>

</asp:Content>