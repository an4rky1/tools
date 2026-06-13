# ============================================================================
# ПОЛИТИКА: Required Labels
# ОПИСАНИЕ: Требует наличия стандартных меток Kubernetes на всех подах
# ВЕРСИЯ: 1.0.0
# ПРИНЦИП: Observability и управление ресурсами требуют строгой маркировки
# ============================================================================
package k8srequiredlabels

# Список обязательных меток
required_labels := {"app.kubernetes.io/name", "app.kubernetes.io/part-of", "app.kubernetes.io/environment"}

violation[{"msg": msg}] {
  provided_labels := {label | input.review.object.metadata.labels[label]}
  missing_labels := required_labels - provided_labels
  count(missing_labels) > 0
  msg := sprintf("Отсутствуют обязательные метки: %v", [missing_labels])
}
