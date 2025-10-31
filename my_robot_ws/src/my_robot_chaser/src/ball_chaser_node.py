#!/usr/bin/env python3

import rclpy
from rclpy.node import Node
from sensor_msgs.msg import Image
from geometry_msgs.msg import Twist
from cv_bridge import CvBridge
import cv2
import numpy as np


class BallChaserNode(Node):
    def __init__(self):
        super().__init__('ball_chaser_node')
        
        # Create publishers and subscribers
        self.cmd_vel_publisher = self.create_publisher(Twist, 'cmd_vel', 10)
        self.image_subscription = self.create_subscription(
            Image,
            'camera/image_raw',
            self.image_callback,
            10
        )
        
        # Initialize CV bridge
        self.bridge = CvBridge()
        
        # Control parameters
        self.linear_speed = 0.2
        self.angular_speed = 0.5
        self.image_center_threshold = 50  # pixels from center to consider "centered"
        
        self.get_logger().info('Ball Chaser Node started!')

    def image_callback(self, msg):
        try:
            # Convert ROS image to OpenCV format
            cv_image = self.bridge.imgmsg_to_cv2(msg, "bgr8")
            
            # Process the image to find white ball
            ball_center = self.detect_white_ball(cv_image)
            
            # Control robot based on ball position
            self.control_robot(ball_center, cv_image.shape[1])
            
        except Exception as e:
            self.get_logger().error(f'Error processing image: {str(e)}')

    def detect_white_ball(self, image):
        """
        Detect white ball in the image using HSV color space
        Returns the center coordinates of the ball, or None if not found
        """
        # Convert BGR to HSV
        hsv = cv2.cvtColor(image, cv2.COLOR_BGR2HSV)

        # Define range for white color in HSV
        # White has high value and low saturation
        lower_white = np.array([0, 0, 200])
        upper_white = np.array([180, 30, 255])
        
        # Create mask for white color
        mask = cv2.inRange(hsv, lower_white, upper_white)
        
        # Apply morphological operations to clean up the mask
        kernel = np.ones((5, 5), np.uint8)
        mask = cv2.morphologyEx(mask, cv2.MORPH_OPEN, kernel)
        mask = cv2.morphologyEx(mask, cv2.MORPH_CLOSE, kernel)
        
        # Find contours
        contours, _ = cv2.findContours(mask, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
        
        if contours:
            # Find the largest contour (assuming it's the ball)
            largest_contour = max(contours, key=cv2.contourArea)
            
            # Calculate moments to find center
            M = cv2.moments(largest_contour)
            if M["m00"] != 0:
                cx = int(M["m10"] / M["m00"])
                cy = int(M["m01"] / M["m00"])
                
                # Draw circle around detected ball for visualization
                cv2.circle(image, (cx, cy), 20, (0, 255, 0), 2)
                
                return (cx, cy)
        
        return None

    def control_robot(self, ball_center, image_width):
        """
        Control robot movement based on ball position
        """
        cmd = Twist()
        
        if ball_center is None:
            # No ball detected, stop the robot
            cmd.linear.x = 0.0
            cmd.angular.z = 0.0
            self.get_logger().info('No ball detected - stopping robot')
        else:
            ball_x, ball_y = ball_center
            image_center_x = image_width // 2
            
            # Calculate distance from center
            distance_from_center = ball_x - image_center_x
            
            if abs(distance_from_center) < self.image_center_threshold:
                # Ball is roughly centered, move forward
                cmd.linear.x = self.linear_speed
                cmd.angular.z = 0.0
                self.get_logger().info('Ball centered - moving forward')
            elif distance_from_center > 0:
                # Ball is on the right side, turn right
                cmd.linear.x = 0.0
                cmd.angular.z = -self.angular_speed
                self.get_logger().info('Ball on right - turning right')
            else:
                # Ball is on the left side, turn left
                cmd.linear.x = 0.0
                cmd.angular.z = self.angular_speed
                self.get_logger().info('Ball on left - turning left')
        
        # Publish the command
        self.cmd_vel_publisher.publish(cmd)


def main(args=None):
    rclpy.init(args=args)
    
    ball_chaser = BallChaserNode()
    
    try:
        rclpy.spin(ball_chaser)
    except KeyboardInterrupt:
        pass
    finally:
        ball_chaser.destroy_node()
        rclpy.shutdown()


if __name__ == '__main__':
    main()
