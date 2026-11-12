admin = User.where(role: :admin).order(:id).first!
result = CrypticSynchronizer.call(user: admin)

case result.status
when :synchronized
  synchronization = result.synchronization
  puts "Catálogo de crípticos sincronizado (versión #{synchronization.version}):"
  puts "  Creados: #{synchronization.created_count}"
  puts "  Actualizados: #{synchronization.updated_count}"
  puts "  Desactivados: #{synchronization.deactivated_count}"
  puts "  Rechazados: #{synchronization.rejected_count}"
when :unchanged
  puts "Catálogo de crípticos: Sin cambios"
when :failed
  puts "No se pudo sincronizar el catálogo de crípticos: #{result.error}"
end
