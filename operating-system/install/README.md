# Installing Arch Linux

## TBD

## Battery Services 

- On install to start the service
```
sudo systemctl enable --now power-profiles-daemon.service
```

- Verify
```
systemctl is-enabled upower.service
systemctl is-enabled power-profiles-daemon.service
```

- Validate service is running
```
systemctl is-active upower.service
systemctl is-active power-profiles-daemon.service
```
