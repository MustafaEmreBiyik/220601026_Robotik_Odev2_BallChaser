# Test Komutları - Yeni Terminaller İçin

Bu komutları `test_project.sh` çalışırken (Gazebo ve RViz açıkken) yeni terminallerde çalıştırın.

## Ön Hazırlık
Her komuttan önce workspace'i source edin:
```bash
cd /home/mustafaemrebiyik/Desktop/odev2/my_robot_ws
source install/setup.bash
```

## 1. TF Ağacı Doğrulama
```bash
source install/setup.bash && ros2 run tf2_tools view_frames
```
**Beklenen Çıktı:** `frames.pdf` dosyası oluşacak ve TF ağacı şu hiyerarşiye sahip olacak:
```
world → odom → base_link → (left_wheel_link, right_wheel_link, caster_link, camera_link)
```

## 2. Manuel İleri Hareket Testi
```bash
source install/setup.bash && ros2 topic pub --once /cmd_vel geometry_msgs/msg/Twist '{linear: {x: 0.2, y: 0.0, z: 0.0}, angular: {x: 0.0, y: 0.0, z: 0.0}}'
```
**Beklenen Davranış:** Robot Gazebo'da ileri doğru hareket etmeli

## 3. Manuel Dönüş Testi
```bash
source install/setup.bash && ros2 topic pub --once /cmd_vel geometry_msgs/msg/Twist '{linear: {x: 0.0, y: 0.0, z: 0.0}, angular: {x: 0.0, y: 0.0, z: 0.5}}'
```
**Beklenen Davranış:** Robot Gazebo'da sola doğru dönmeli

## 4. Topic Listesi Kontrolü
```bash
source install/setup.bash && ros2 topic list
```
**Beklenen Çıktı:** Şu topic'ler görünmeli:
- `/camera/image_raw`
- `/cmd_vel`
- `/odom`
- `/robot_description`

## 5. Ball Chaser Düğümü Kontrolü
```bash
source install/setup.bash && ros2 node list | grep chaser
```
**Beklenen Çıktı:** `ball_chaser_node` düğümü listelenmeli

## 6. Kamera Görüntüsü Kontrolü
```bash
source install/setup.bash && ros2 topic echo /camera/image_raw --once
```
**Beklenen Çıktı:** Kamera görüntü verisi (binary format)

## 7. Robot Durumu Kontrolü
```bash
source install/setup.bash && ros2 topic echo /robot_description --once
```
**Beklenen Çıktı:** URDF modeli XML içeriği

## 8. Odometri Kontrolü
```bash
source install/setup.bash && ros2 topic echo /odom --once
```
**Beklenen Çıktı:** Robot pozisyon ve hız bilgileri

## 9. Ball Chaser Log Kontrolü
```bash
source install/setup.bash && ros2 topic echo /rosout | grep ball_chaser
```
**Beklenen Çıktı:** Ball chaser düğümünün log mesajları

## 10. Sürekli Hareket Testi (5 saniye)
```bash
source install/setup.bash && timeout 5s ros2 topic pub /cmd_vel geometry_msgs/msg/Twist '{linear: {x: 0.1, y: 0.0, z: 0.0}, angular: {x: 0.0, y: 0.0, z: 0.0}}' --rate 10
```
**Beklenen Davranış:** Robot 5 saniye boyunca yavaşça ileri hareket etmeli

## 11. Sürekli Dönüş Testi (5 saniye)
```bash
source install/setup.bash && timeout 5s ros2 topic pub /cmd_vel geometry_msgs/msg/Twist '{linear: {x: 0.0, y: 0.0, z: 0.0}, angular: {x: 0.0, y: 0.0, z: 0.3}}' --rate 10
```
**Beklenen Davranış:** Robot 5 saniye boyunca yavaşça dönmeli

## 12. Robot Durdurma
```bash
source install/setup.bash && ros2 topic pub --once /cmd_vel geometry_msgs/msg/Twist '{linear: {x: 0.0, y: 0.0, z: 0.0}, angular: {x: 0.0, y: 0.0, z: 0.0}}'
```
**Beklenen Davranış:** Robot durmalı

## Sorun Giderme

### Gazebo açılmıyorsa:
```bash
# Gazebo'yu manuel başlat
gazebo --version
```

### RViz açılmıyorsa:
```bash
# RViz'i manuel başlat
rviz2
```

### Topic'ler görünmüyorsa:
```bash
# Bridge'leri kontrol et
ros2 node list | grep bridge
```

### Ball chaser çalışmıyorsa:
```bash
# Düğümü manuel başlat
ros2 run my_robot_chaser ball_chaser_node.py
```
