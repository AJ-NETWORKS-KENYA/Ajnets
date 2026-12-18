document.addEventListener('DOMContentLoaded', function() {
    const banner = document.getElementById('cookie-consent-banner');
    const acceptBtn = document.getElementById('btn-accept-cookies');
    const rejectBtn = document.getElementById('btn-reject-cookies');
    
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
