# ARCHITECHTURE DOC

## Project Overview

Multiple devices being deployed to, currently one Raspberry Pi for most compute, and one Jetson Orin for ML and other compute-heavy tasks.

- Middleware: Zenoh for transit, Protobufs for encoding.
- Language: Primarily Rust, with C++ and Python nodes when needed.

## File Layout

### Interfaces
This directory is where we define our protobufs, as well as a yaml file for topics that we can use to codegen typed helpers later.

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

