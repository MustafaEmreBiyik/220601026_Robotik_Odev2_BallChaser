#!/usr/bin/env python3

import os
from ament_index_python.packages import get_package_share_directory
from launch import LaunchDescription
from launch.actions import DeclareLaunchArgument, IncludeLaunchDescription, ExecuteProcess
from launch.conditions import IfCondition
from launch.launch_description_sources import PythonLaunchDescriptionSource
from launch.substitutions import LaunchConfiguration, PathJoinSubstitution
from launch_ros.actions import Node
from launch_ros.substitutions import FindPackageShare


def generate_launch_description():
    # Package directories
    pkg_share = FindPackageShare(package='my_robot_bringup').find('my_robot_bringup')
    pkg_gazebo = FindPackageShare(package='my_robot_gazebo').find('my_robot_gazebo')
    pkg_description = FindPackageShare(package='my_robot_description').find('my_robot_description')
    pkg_chaser = FindPackageShare(package='my_robot_chaser').find('my_robot_chaser')
    
    # Paths
    world_file = os.path.join(pkg_gazebo, 'worlds', 'ball_world.world')
    robot_urdf = os.path.join(pkg_description, 'urdf', 'my_robot.urdf')
    rviz_config = os.path.join(pkg_share, 'rviz', 'robot_view.rviz')
    
    # Launch arguments
    use_sim_time = LaunchConfiguration('use_sim_time', default='true')
    world = LaunchConfiguration('world', default=world_file)
    use_rviz = LaunchConfiguration('use_rviz', default='true')
    use_ball_chaser = LaunchConfiguration('use_ball_chaser', default='true')
    
    # Robot state publisher
    robot_state_publisher = Node(
        package='robot_state_publisher',
        executable='robot_state_publisher',
        name='robot_state_publisher',
        output='screen',
        parameters=[{
            'use_sim_time': use_sim_time,
            'robot_description': open(robot_urdf, 'r').read()
        }]
    )

    # Joint state publisher
    joint_state_publisher = Node(
        package='joint_state_publisher_gui',
        executable='joint_state_publisher_gui',
        name='joint_state_publisher',
        output='screen',
        parameters=[{'use_sim_time': use_sim_time}]
    )

    # Gazebo
    gazebo = IncludeLaunchDescription(
        PythonLaunchDescriptionSource([
            PathJoinSubstitution([
                FindPackageShare('gazebo_ros'),
                'launch',
                'gazebo.launch.py'
            ])
        ]),
        launch_arguments={'world': world}.items()
    )

    # Spawn robot
    spawn_entity = Node(
        package='gazebo_ros',
        executable='spawn_entity.py',
        arguments=['-topic', 'robot_description', '-entity', 'my_robot'],
        output='screen'
    )

    # RViz
    # rviz = Node(
    #     package='rviz2',
    #     executable='rviz2',
    #     name='rviz2',
    #     output='screen',
    #     arguments=['-d', rviz_config],
    #     condition=IfCondition(use_rviz),
    #     parameters=[{'use_sim_time': use_sim_time}]
    # )

    # Ball chaser node
    ball_chaser = IncludeLaunchDescription(
        PythonLaunchDescriptionSource([
            PathJoinSubstitution([
                FindPackageShare('my_robot_chaser'),
                'launch',
                'ball_chaser.launch.py'
            ])
        ]),
        condition=IfCondition(use_ball_chaser)
    )

    # Bridge for Gazebo-ROS communication
    bridge_cmd_vel = Node(
        package='ros_gz_bridge',
        executable='parameter_bridge',
        arguments=['/cmd_vel@geometry_msgs/msg/Twist@gz.msgs.Twist'],
        output='screen'
    )

    bridge_camera = Node(
        package='ros_gz_bridge',
        executable='parameter_bridge',
        arguments=['/camera/image_raw@sensor_msgs/msg/Image@gz.msgs.Image'],
        output='screen'
    )

    bridge_odom = Node(
        package='ros_gz_bridge',
        executable='parameter_bridge',
        arguments=['/odom@nav_msgs/msg/Odometry@gz.msgs.Odometry'],
        output='screen'
    )

    return LaunchDescription([
        # Launch arguments
        DeclareLaunchArgument('use_sim_time', default_value='true'),
        DeclareLaunchArgument('world', default_value=world_file),
        DeclareLaunchArgument('use_rviz', default_value='true'),
        DeclareLaunchArgument('use_ball_chaser', default_value='true'),
        
        # Core nodes
        robot_state_publisher,
        # joint_state_publisher,
        
        # Gazebo
        gazebo,
        spawn_entity,
        
        # Bridges
        bridge_cmd_vel,
        bridge_camera,
        bridge_odom,
        
        # Visualization and control
        # rviz,
        ball_chaser,
    ])
