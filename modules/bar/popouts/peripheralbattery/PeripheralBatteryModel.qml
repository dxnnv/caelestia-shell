import Quickshell
import Quickshell.Services.UPower

ScriptModel {
    id: root

    required property list<string> excluded
    readonly property list<int> ignored: [UPowerDeviceType.Unknown, UPowerDeviceType.LinePower, UPowerDeviceType.Ups]

    values: UPower.devices.values.filter(d => {
        if (!d.isPresent || d.powerSupply || ignored.includes(d.type))
            return false;

        return !root.excluded.includes(d.model) && !root.excluded.includes(d.nativePath);
    })
}
