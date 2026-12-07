(function() {
    'use strict';

    if (window.__remExtensionInitialized) return;
    window.__remExtensionInitialized = true;

    document.addEventListener('keydown', handleKeyDown, true);

    function handleKeyDown(e) {
        const isCmdOrCtrl = e.ctrlKey || e.metaKey;
        const isShift = e.shiftKey;

        if (isCmdOrCtrl && isShift && e.key === 's') {
            e.preventDefault();
            e.stopPropagation();

            saveCurrentPage();
            return false;
        }
    }

    function saveCurrentPage() {
        const metadata = extractPageMetadata();
        
        chrome.storage.sync.get(['defaultPriority'], (result) => {
            const priority = result.defaultPriority || 'medium';
            
            const pageData = {
                url: window.location.href,
                title: document.title,
                contentType: detectContentType(),
                thumbnailUrl: metadata.thumbnailUrl,
                description: metadata.description,
                priority: priority
            };

            chrome.runtime.sendMessage({
                type: 'SAVE_ITEM',
                ...pageData
            }, (response) => {
                if (chrome.runtime.lastError) {
                    showNotification('Failed to save - extension error', 'error');
                    return;
                }

                if (response?.success) {
                    showNotification('Saved to rem', 'success');
                } else {
                    showNotification(response?.error || 'Failed to save', 'error');
                }
            });
        });
    }

    function detectContentType() {
        const url = window.location.href.toLowerCase();

        if (document.contentType?.startsWith('image/') ||
            /\.(jpg|jpeg|png|gif|webp|svg)(\?.*)?$/i.test(url)) {
            return 'image';
        }

        if (document.querySelector('video') ||
            /youtube\.com|youtu\.be|vimeo\.com|tiktok\.com/i.test(url)) {
            return 'video';
        }

        return 'link';
    }

    function showNotification(message, type) {
        const existing = document.getElementById('rem-notification');
        if (existing) existing.remove();

        const notification = document.createElement('div');
        notification.id = 'rem-notification';
        notification.className = type === 'success' ? 'rem-toast rem-toast--success' : 'rem-toast rem-toast--error';
        notification.setAttribute('role', type === 'success' ? 'status' : 'alert');

        notification.style.cssText = `
            position: fixed;
            top: 20px;
            right: 20px;
            display: flex;
            align-items: center;
            gap: 10px;
            padding: 12px 20px;
            background: var(--rem-bg);
            color: var(--rem-fg);
            border: 1px solid var(--rem-border);
            border-radius: 999px;
            font-family: 'DM Sans', -apple-system, BlinkMacSystemFont, sans-serif;
            font-size: 14px;
            font-weight: 500;
            z-index: 2147483647;
            box-shadow: var(--rem-shadow);
            animation: rem-slide-in 0.3s ease;
            pointer-events: none;
        `;

        const dot = document.createElement('span');
        dot.className = 'rem-toast__dot';
        const label = document.createElement('span');
        label.textContent = message;
        notification.appendChild(dot);
        notification.appendChild(label);

        if (!document.getElementById('rem-extension-toast-styles')) {
            const styles = document.createElement('style');
            styles.id = 'rem-extension-toast-styles';
            styles.textContent = `
                #rem-notification {
                    --rem-bg: #F5F5F4;
                    --rem-fg: #111111;
                    --rem-border: #E2E2DE;
                    --rem-accent: #12836B;
                    --rem-shadow: 0 6px 20px rgba(0, 0, 0, 0.14);
                }
                @media (prefers-color-scheme: dark) {
                    #rem-notification {
                        --rem-bg: #1E1E1E;
                        --rem-fg: #F5F5F5;
                        --rem-border: #2A2A2A;
                        --rem-accent: #2FBF9A;
                        --rem-shadow: 0 6px 20px rgba(0, 0, 0, 0.45);
                    }
                }
                .rem-toast__dot {
                    display: inline-flex;
                    align-items: center;
                    justify-content: center;
                    width: 18px;
                    height: 18px;
                    flex: 0 0 18px;
                    border-radius: 50%;
                    font-size: 11px;
                    font-weight: 700;
                    line-height: 1;
                }
                .rem-toast--success .rem-toast__dot {
                    background: var(--rem-accent);
                    color: #FFFFFF;
                }
                .rem-toast--success .rem-toast__dot::after {
                    content: '\\2713';
                }
                .rem-toast--error .rem-toast__dot {
                    background: var(--rem-bg);
                    color: var(--rem-fg);
                    border: 1px solid var(--rem-border);
                }
                .rem-toast--error .rem-toast__dot::after {
                    content: '!';
                }
                @keyframes rem-slide-in {
                    from {
                        transform: translateX(100px);
                        opacity: 0;
                    }
                    to {
                        transform: translateX(0);
                        opacity: 1;
                    }
                }
                @keyframes rem-fade-out {
                    from { opacity: 1; }
                    to { opacity: 0; }
                }
            `;
            document.head.appendChild(styles);
        }

        document.body.appendChild(notification);

        setTimeout(() => {
            notification.style.animation = 'rem-fade-out 0.3s ease forwards';
            setTimeout(() => notification.remove(), 300);
        }, 3000);
    }

    chrome.runtime.onMessage.addListener((message, sender, sendResponse) => {
        if (message.type === 'GET_PAGE_DATA') {
            const metadata = extractPageMetadata();
            sendResponse({
                url: window.location.href,
                title: document.title,
                ...metadata
            });
            return true;
        }

        if (message.type === 'SHOW_NOTIFICATION') {
            showNotification(message.message, message.notificationType);
            sendResponse({ success: true });
            return true;
        }
    });

    function extractPageMetadata() {
        const getMeta = (selectors) => {
            for (const selector of selectors) {
                const el = document.querySelector(selector);
                if (el?.getAttribute('content')) {
                    return el.getAttribute('content');
                }
            }
            return '';
        };

        const description = getMeta([
            'meta[name="description"]',
            'meta[property="og:description"]',
            'meta[name="twitter:description"]',
        ]);

        let thumbnailUrl = getMeta([
            'meta[property="og:image:secure_url"]',
            'meta[property="og:image"]',
            'meta[name="twitter:image"]',
        ]);

        if (thumbnailUrl && !thumbnailUrl.startsWith('http')) {
            try {
                thumbnailUrl = new URL(thumbnailUrl, window.location.href).href;
            } catch {
                thumbnailUrl = '';
            }
        }

        return {
            description: description.slice(0, 500),
            thumbnailUrl: thumbnailUrl.slice(0, 1000),
        };
    }
})();
