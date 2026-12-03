# Configuração AdMob SSV

A aplicação adiciona créditos de produção apenas depois de validar a assinatura
SSV do AdMob. Configure o URL de callback da unidade de anúncios recompensados
para:

```text
https://roast-rizz-api.rusobrg.workers.dev/ssv
```

Na consola AdMob, abra a unidade de anúncios recompensados Android e guarde
este URL no campo de verificação do servidor. Configure os IDs de aplicação e
unidade de anúncios do AdMob no ambiente local da compilação, sem os colocar em
documentação pública nem no código do Worker.

## Comportamento dos créditos

- O cliente envia o ID do utilizador Firebase em `custom_data`, através de
  `ServerSideVerificationOptions`.
- O Worker valida a assinatura ECDSA do Google e regista o `transaction_id`
  numa tabela D1 com chave única antes de adicionar três créditos.
- Repetições do mesmo callback não adicionam créditos novamente.
- Não existe endpoint de resgate de recompensas acessível pelo cliente.
- Builds debug/profile usam um anúncio simulado e créditos locais; isso não
  testa o callback SSV nem altera o saldo de produção.

## Configuração do Worker

Configure estes segredos Cloudflare:

```powershell
npx wrangler secret put AZURE_ENDPOINT
npx wrangler secret put AZURE_DEPLOYMENT
npx wrangler secret put AZURE_API_KEY
```

Antes do deploy, aplique a migração de idempotência e transações descrita em
[deployment.md](deployment.md). O Worker exige Firebase Auth e App Check nas
rotas da aplicação.

## Validação

1. Execute `npm test` dentro de `workers/` e `flutter test` na raiz.
2. Para validar recompensas reais, instale uma build release num dispositivo
   Android e configure anúncios de teste no AdMob.
3. Confirme nos logs Cloudflare que o callback `/ssv` recebeu uma assinatura
   válida e confirme que o saldo aumentou uma única vez.

Consulte [admob-ssv-setup.md](admob-ssv-setup.md) para o resumo e
[workers/README.md](../workers/README.md) para o processo de deploy.
