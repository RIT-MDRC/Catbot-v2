# ARCHITECHTURE DOC

## Project Overview

Multiple devices being deployed to, currently one Raspberry Pi for most compute, and one Jetson Orin for ML and other compute-heavy tasks.

- Middleware: Zenoh for transit, Protobufs for encoding.
- Language: Primarily Rust, with C++ and Python nodes when needed.

## File Layout

### Interfaces
This directory is where we define our protobufs, as well as a yaml file for topics that we can use to codegen typed helpers later.

Folders mirror the proto packages, so `catbot/drive/cmd.proto` will declare `package catbot.drive`.
Folders miorror the proto packages, so `catbot/drive/cmd.proto` will declare `package catbot.drive`.

```
interfaces/
    topics.yaml
    msgs/
        catbot/
            drive/cmd.proto
            sensors/imu.proto
            vision/obstacles.proto
```

`topics.yaml` allows us to codegen typed helpers later, with predefined priority, reliability, etc

```yaml
# topics.yaml
topics:
  drive_cmd:
    key: catbot/drive/cmd
    type: catbot.drive.DriveCmd
    kind: pub            # pub | query
    reliability: reliable
    priority: real_time  # maps to zenoh Priority

  imu:
    key: catbot/sensors/imu
    type: catbot.sensors.Imu
    kind: pub
    reliability: best_effort

  obstacles:
    key: catbot/vision/obstacles
    type: catbot.vision.Obstacles
    kind: pub
    reliability: best_effort

  set_param:
    key: catbot/params/**
    request: catbot.common.SetParamRequest
    reply: catbot.common.SetParamReply
    kind: query
```
