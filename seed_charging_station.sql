USE charge_db;

INSERT INTO charging_station (
  id,
  name,
  description,
  mode,
  power,
  service_fee,
  peak_price,
  normal_price,
  valley_price,
  max_queue_length,
  total_charge_amount,
  total_charge_count,
  total_charge_fee,
  total_charge_time,
  total_fee,
  total_service_fee,
  updated_at
) VALUES
  (1, 'high_power1', 'high_power', 1, 0.00833, 0.40, 1.00, 0.70, 0.40, 2, 0.00, 0, 0.00, 0, 0.00, 0.00, NOW()),
  (2, 'high_power2', 'high_power', 1, 0.00833, 0.40, 1.00, 0.70, 0.40, 2, 0.00, 0, 0.00, 0, 0.00, 0.00, NOW()),
  (3, 'low_power1', 'low_power', 0, 0.00194, 0.40, 1.00, 0.70, 0.40, 2, 0.00, 0, 0.00, 0, 0.00, 0.00, NOW()),
  (4, 'low_power2', 'low_power', 0, 0.00194, 0.40, 1.00, 0.70, 0.40, 2, 0.00, 0, 0.00, 0, 0.00, 0.00, NOW()),
  (5, 'low_power3', 'low_power', 0, 0.00194, 0.40, 1.00, 0.70, 0.40, 2, 0.00, 0, 0.00, 0, 0.00, 0.00, NOW())
ON DUPLICATE KEY UPDATE
  description = VALUES(description),
  mode = VALUES(mode),
  power = VALUES(power),
  service_fee = VALUES(service_fee),
  peak_price = VALUES(peak_price),
  normal_price = VALUES(normal_price),
  valley_price = VALUES(valley_price),
  max_queue_length = VALUES(max_queue_length),
  updated_at = VALUES(updated_at);
