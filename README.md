# terraform-gcp-infrastructure

[![validar](https://github.com/samela-pessoa/terraform-gcp-infrastructure/actions/workflows/validar.yml/badge.svg)](https://github.com/samela-pessoa/terraform-gcp-infrastructure/actions/workflows/validar.yml)

Ambiente `dev` em GCP com rede, máquina virtual e GKE privado, montado com os módulos de [terraform-gcp-modules](https://github.com/samela-pessoa/terraform-gcp-modules). Os nomes e valores são fictícios.

## Arquitetura

![Ambiente dev em GCP: VPC com uma subnet para a VM e outra para os nós do GKE, SSH pelo Identity-Aware Proxy e saída pelo Cloud NAT](docs/arquitetura.drawio.svg)

> Arquitetura proposta, desenhada a partir do código. Ainda sem `apply`. A única entrada é o SSH pelo Identity-Aware Proxy, que exige identidade autorizada no Google Cloud.

## Decisões

| Decisão | Motivo | Limite ou troca |
|---|---|---|
| API do GKE privada, liberada para a subnet da VM | A administração do cluster não fica exposta na internet | `kubectl` só funciona pela VM ou por outra rede autorizada |
| SSH só pelo Identity-Aware Proxy | A VM não precisa de IP público nem de VPN | Quem acessa precisa das permissões de IAP e de OS Login |
| Conta de serviço própria para os nós | Privilégio mínimo: recebe só `roles/container.defaultNodeServiceAccount` | Outros acessos precisam ser concedidos de forma explícita |
| Faixas próprias para pods e services | O tamanho da rede do cluster fica previsto desde o início | São faixas grandes: `10.32.0.0/14` e `10.36.0.0/20` |
| Cluster em uma zona só | Menor custo em `dev` | Se a zona cair, o cluster cai. Em produção, a recomendação é um cluster regional |
| `deletion_protection` desligado | Permite destruir o ambiente de desenvolvimento | Em produção, deve ficar ligado, que é o padrão do módulo |
| Ambiente escrito em JSON (`.tf.json`) | Formato escolhido por quem mantém, por ser mais fácil de editar | O `terraform fmt` não confere esses arquivos, e as expressões ficam em texto, como `${var.nome}` |
| Módulos fixados em `v1.0.0` | Uma mudança no módulo só chega aqui quando a tag é trocada | A atualização é manual |

O cluster exige GKE `1.36.4-gke.1469000` ou mais novo, porque é criado sem o node pool padrão.

## Estrutura

```text
.github/workflows/validar.yml  # lint, validate e testes em push e pull request para a main
docs/arquitetura.drawio.svg    # desenho da arquitetura, abre e edita no draw.io
environments/dev/
├── main.tf.json               # módulos e ligações entre eles
├── providers.tf.json          # versão do Terraform e do provider
├── .terraform.lock.hcl        # versão e hash exatos do provider
├── backend.tf.json            # estado remoto
├── terraform.tfvars.json      # valores do ambiente
└── tests/plan.tftest.hcl      # plan com provider simulado
```

Um ambiente novo é uma pasta nova em `environments/`, com o próprio estado e os próprios valores.

Os nomes seguem `<tipo>-<aplicação>-<ambiente>`. As labels `empresa`, `produto`, `aplicacao`, `owner`, `centro-custo`, `ambiente` e `managed-by` são montadas uma vez em `locals`.

## Como usar

Para validar, sem login na cloud (Terraform 1.10 ou mais novo):

```bash
cd environments/dev
terraform init -backend=false
terraform validate
terraform test
```

Para aplicar, troque o `project` em `terraform.tfvars.json`, ative as APIs Compute Engine, Kubernetes Engine, IAM e Cloud Resource Manager, crie o bucket do estado no Cloud Storage e ajuste `backend.tf.json`. O `apply` gera custo.

```bash
gcloud auth application-default login
terraform init
terraform plan -out=tfplan
terraform apply tfplan
```

## Status

| Etapa | Situação |
|---|---|
| Código do ambiente `dev` | Implementado |
| `validate` e `test` com provider simulado | Validado |
| `plan` e `apply` em uma conta GCP | Ainda não executado |

O `terraform fmt` não confere arquivos `.tf.json`. Aqui, o lint cobre só o arquivo de teste, e o `validate` confere a configuração.

## Repositórios relacionados

- [terraform-gcp-modules](https://github.com/samela-pessoa/terraform-gcp-modules): módulos usados aqui.
- [infrastructure-terraform-ci-cd](https://github.com/samela-pessoa/infrastructure-terraform-ci-cd): pipeline de criação e destruição. O workflow deste repositório usa o mesmo script para lint, validate e testes.
