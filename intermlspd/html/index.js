(() => {
    'use strict';

    const form = document.getElementById('form');
    const container = document.getElementById('container');
    const input = document.getElementById('input');
    const close = document.getElementById('close');
    const submit = document.getElementById('submit');
    const feedback = document.getElementById('feedback');
    let pending = false;

    async function post(action, body = {}) {
        if (pending) return;
        pending = true;
        submit.disabled = true;
        feedback.textContent = '';
        try {
            const response = await fetch(`https://${GetParentResourceName()}/${action}`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json; charset=UTF-8' },
                body: JSON.stringify(body),
            });
            if (!response.ok) throw new Error('NUI callback failed');
        } catch {
            feedback.textContent = 'Das Fenster konnte die Anfrage nicht senden. Bitte erneut versuchen.';
        } finally {
            pending = false;
            submit.disabled = false;
        }
    }

    window.addEventListener('message', ({ data }) => {
        if (data?.type !== 'ui' || typeof data.status !== 'boolean') return;
        container.hidden = !data.status;
        if (data.status) input.focus();
    });

    document.addEventListener('keydown', (event) => {
        if (event.key !== 'Escape' || container.hidden) return;
        event.preventDefault();
        void post('exit');
    });
    close.addEventListener('click', () => void post('exit'));
    form.addEventListener('submit', (event) => {
        event.preventDefault();
        const text = input.value.trim();
        if (!text || text.length > 100) {
            feedback.textContent = 'Bitte gib einen Link mit höchstens 100 Zeichen ein.';
            input.focus();
            return;
        }
        void post('main', { text });
    });
})();
