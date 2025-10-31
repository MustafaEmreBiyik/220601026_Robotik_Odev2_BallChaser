#!/usr/bin/env python3

from launch import LaunchDescription
from launch_ros.actions import Node


def generate_launch_description():
    return LaunchDescription([
        Node(
            package='my_robot_chaser',
            executable='ball_chaser_node.py',
            name='ball_chaser_node',
            output='screen',
            remappings=[
                ('/camera/image_raw', '/camera1/image_raw')
            ]
        ),
    ])
