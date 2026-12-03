# AdMob SSV - Guia Rápido (Atalho)

## 🏃 Versão Rápida - 5 Passos

### 1️⃣ Abra AdMob
```
https://admob.google.com → Aplicações → roast-n-rizz
```

### 2️⃣ Vá para Definições
```
Menu (⋮) → Definições da aplicação
```

### 3️⃣ Procure "Monetização" → "Anúncios Recompensados"

### 4️⃣ Cole o URL de Callback SSV
```
URL: https://roast-rizz-api.rusobrg.workers.dev/ssv
```
Procure o campo **"URL de verificação no servidor"** ou **"Server-side verification callback"**

### 5️⃣ Clique em Guardar

---

## ✅ Verificação Rápida

Depois de guardar, verifique:

```
✓ URL de Callback: https://roast-rizz-api.rusobrg.workers.dev/ssv
✓ ADMOB_APP_ID_ANDROID em .env
✓ ADMOB_REWARDED_AD_UNIT_ANDROID em .env
✓ Dispositivos de teste adicionados (opcional)
✓ Anúncios de teste ativados (recomendado)
```

---

## 🧪 Testar

```bash
# Terminal 1: Inicie o worker
cd workers && wrangler dev

# Terminal 2: Execute a app
flutter run
```

Em debug/profile, a app usa um anúncio simulado e adiciona créditos apenas ao
armazenamento local. Esse fluxo não testa SSV nem altera créditos de produção.
Para validar SSV, use uma build release num dispositivo com anúncios de teste
configurados no AdMob e confirme o callback e o saldo no Worker.

---

## 🔗 Referência Completa
Ver: [docs/admob-ssv-configuracao-pt.md](admob-ssv-configuracao-pt.md)
