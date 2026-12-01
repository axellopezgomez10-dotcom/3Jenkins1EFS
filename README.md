# 🚀 3Jenkins1EFS

![Terraform](https://img.shields.io/badge/Terraform-844FBA?style=for-the-badge&logo=terraform&logoColor=white)
![AWS ECS](https://img.shields.io/badge/AWS_ECS_Fargate-FF9900?style=for-the-badge&logo=amazonecs&logoColor=white)
![Amazon EFS](https://img.shields.io/badge/Amazon_EFS-569A31?style=for-the-badge&logo=amazonefs&logoColor=white)
![Jenkins](https://img.shields.io/badge/Jenkins-D24939?style=for-the-badge&logo=jenkins&logoColor=white)
![CloudWatch](https://img.shields.io/badge/CloudWatch-FF4F8B?style=for-the-badge&logo=amazoncloudwatch&logoColor=white)

Infraestructura como código con **Terraform** para desplegar una arquitectura distribuida de **Jenkins sobre AWS ECS Fargate**, con almacenamiento persistente compartido en **Amazon EFS** y escalado automático de agentes controlado por **Amazon CloudWatch**.

---

## 🧠 ¿Cómo funciona la arquitectura?

El proyecto separa la orquestación de las ejecuciones para evitar sobrecargar el servidor principal y optimizar costes en la nube:

* **Controlador Jenkins (Master):** Gestiona la interfaz web (expuesta a través de un Application Load Balancer), la programación de pipelines, credenciales y plugins. No ejecuta builds pesados directamente.
* **Pool de 3 Agentes Base (`agent-1`, `agent-2`, `agent-3`):** Tres servicios independientes en **ECS Fargate** siempre activos (`1` tarea cada uno) listos para absorber ejecuciones en paralelo sin tiempos de arranque en frío.
* **Agente Elástico bajo demanda (`agent-4`):** Un cuarto agente configurado con **Auto Scaling dinámico (`0 → 1`)**. Permanece apagado (`0` tareas) cuando el clúster está tranquilo para ahorrar costes, y se levanta automáticamente cuando hay picos de trabajo.
* **1 Sistema de Archivos Compartido (`Amazon EFS`):** Tanto el controlador como los agentes montan el mismo volumen persistente (`/var/jenkins_home`), asegurando que los workspaces, cachés de compilación, plugins y configuraciones sobrevivan aunque se destruyan y recreen los contenedores.

---

## ⚡ Auto Scaling Inteligente (`agent-4`)

En lugar de vigilar cada agente por separado, **CloudWatch** evalúa una métrica matemática combinada (`MAX([m1, m2, m3])`) sobre el porcentaje de `CPUUtilization` de los tres agentes base:

| Evento | Condición en CloudWatch | Acción en ECS Fargate |
| :--- | :--- | :--- |
| **Pico de carga (Scale-Out)** | El máximo de CPU entre `agent-1`, `agent-2` o `agent-3` supera el **40%** durante **1 minuto**. | Se dispara la alarma y **Application Auto Scaling** levanta `agent-4` (`0 → 1` tarea) para repartir la cola de builds. |
| **Vuelta a la calma (Scale-In)** | El máximo de CPU de los agentes base cae por debajo del **35%** de forma sostenida. | Se reduce la capacidad de `agent-4` (`1 → 0` tareas), eliminando el gasto de cómputo innecesario. |

---

## 📊 Observabilidad y Monitorización

* **Dashboard en CloudWatch (`cpu-uso-max`):** Gráfica en tiempo real con el consumo porcentual de CPU de los 4 agentes y la línea de umbral crítico al `40%`.
* **Integración en Jenkins:** Vista personalizada (`Cpu-usage`) dentro del propio panel de Jenkins mediante *Dashboard View* con acceso directo a las métricas en vivo de AWS.

---

## 🚀 Despliegue y Gestión

```bash
# 1. Clonar el repositorio
git clone [https://github.com/axellopezgomez10-dotcom/3Jenkins1EFS.git](https://github.com/axellopezgomez10-dotcom/3Jenkins1EFS.git)
cd 3Jenkins1EFS

# 2. Inicializar y desplegar toda la infraestructura
terraform init
terraform apply

# 3. Una vez hecho el apply desde logs obtenemos la contraseña de Jenkins y creamos los agentes desde nodes, por último almacenamos los secretos en aws de estos #nodes y añadimos el arn a tfvars
