document.addEventListener('DOMContentLoaded', function() {
    const banner = document.getElementById('cookie-consent-banner');
    const acceptBtn = document.getElementById('btn-accept-cookies');
    const rejectBtn = document.getElementById('btn-reject-cookies');
    
    const LINKEDIN_PARTNER_ID = '11642785';

    // Check if user has already made a choice
    const consentChoice = localStorage.getItem('consentChoice');
    
    if (!consentChoice) {
        // Show banner if no choice made
        setTimeout(() => {
            banner.classList.add('show');
        }, 1000);
    } else if (consentChoice === 'granted') {
        loadGoogleAnalytics();
        loadMetricoolTracker();
        loadLinkedInInsightTag();
    }

    function loadGoogleAnalytics() {
        if (document.getElementById('gtag-script')) return;
        const script = document.createElement('script');
        script.id = 'gtag-script';
        script.async = true;
        script.src = 'https://www.googletagmanager.com/gtag/js?id=G-2E6LLT0TT7';
        document.head.appendChild(script);
    }

    function loadMetricoolTracker() {
        if (document.getElementById('metricool-tracker-script')) return;
        const script = document.createElement('script');
        script.id = 'metricool-tracker-script';
        script.async = true;
        script.src = 'https://tracker.metricool.com/resources/be.js';
        script.onload = () => {
            if (window.beTracker && typeof window.beTracker.t === 'function') {
                window.beTracker.t({ hash: 'e46f6f1f548ef1c24cc120ed3c20a69b' });
            }
        };
        document.head.appendChild(script);
    }

    function loadLinkedInInsightTag() {
        window._linkedin_consent_revoked = false;
        window._linkedin_partner_id = LINKEDIN_PARTNER_ID;
        window._linkedin_data_partner_ids = window._linkedin_data_partner_ids || [];
        if (window._linkedin_data_partner_ids.indexOf(LINKEDIN_PARTNER_ID) === -1) {
            window._linkedin_data_partner_ids.push(LINKEDIN_PARTNER_ID);
        }
        if (typeof window.lintrk !== 'function' || window.lintrk._ajConsentGuard) {
            const lintrkStub = function(a, b) {
                if (window._linkedin_consent_revoked) return;
                lintrkStub.q.push([a, b]);
            };
            lintrkStub.q = [];
            window.lintrk = lintrkStub;
        }
        if (document.getElementById('linkedin-insight-script')) return;
        const script = document.createElement('script');
        script.id = 'linkedin-insight-script';
        script.type = 'text/javascript';
        script.async = true;
        script.src = 'https://snap.licdn.com/li.lms-analytics/insight.min.js';
        document.head.appendChild(script);
    }

    function disableLinkedInInsightTag() {
        window._linkedin_consent_revoked = true;
        window._linkedin_partner_id = null;
        window._linkedin_data_partner_ids = [];
        const disabledLintrk = function() {};
        disabledLintrk.q = [];
        disabledLintrk._ajConsentGuard = true;
        window.lintrk = disabledLintrk;
    }

    function updateConsent(granted) {
        const status = granted ? 'granted' : 'denied';
        
        // Update Google Consent Mode
        if (typeof gtag === 'function') {
            gtag('consent', 'update', {
                'ad_storage': status,
                'ad_user_data': status,
                'ad_personalization': status,
                'analytics_storage': status
            });
        }

        if (granted) {
            loadGoogleAnalytics();
            loadMetricoolTracker();
            loadLinkedInInsightTag();
        } else {
            disableLinkedInInsightTag();
        }

        // Save to local storage
        localStorage.setItem('consentChoice', status);
        
        // Hide banner
        banner.classList.remove('show');
    }

    if (acceptBtn) {
        acceptBtn.addEventListener('click', () => {
            updateConsent(true);
        });
    }

    if (rejectBtn) {
        rejectBtn.addEventListener('click', () => {
            updateConsent(false);
        });
    }
});
