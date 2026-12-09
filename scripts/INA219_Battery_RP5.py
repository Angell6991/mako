#!/bin/python

import smbus

_REG_CONFIG = 0x00
_REG_BUSVOLTAGE = 0x02
_REG_CURRENT = 0x04
_REG_CALIBRATION = 0x05


class INA219:

    def __init__(self, i2c_bus=1, addr=0x41):
        self.bus = smbus.SMBus(i2c_bus)
        self.addr = addr
        self.current_lsb = 0.0001
        self.cal_value = 4096

        self.bus.write_i2c_block_data(
            self.addr, _REG_CALIBRATION, [0x10, 0x00]
        )

        config = 0x399F
        self.bus.write_i2c_block_data(
            self.addr, _REG_CONFIG,
            [(config >> 8) & 0xFF, config & 0xFF]
        )

    def read(self, register):
        data = self.bus.read_i2c_block_data(
            self.addr, register, 2
        )

        value = (data[0] << 8) | data[1]

        if value & 0x8000:
            value -= 65536

        return value

    def get_voltage(self):
        value = self.read(_REG_BUSVOLTAGE)
        return (value >> 3) * 0.004

    def get_current(self):
        self.bus.write_i2c_block_data(
            self.addr, _REG_CALIBRATION, [0x10, 0x00]
        )

        return self.read(_REG_CURRENT) * self.current_lsb


if __name__ == "__main__":

    ina219 = INA219(addr=0x41)

    voltage = ina219.get_voltage()
    current = ina219.get_current()

    # Calcular porcentaje de batería (9V - 12.6V)
    percentage = ((voltage - 9) / 3.6) * 100
    percentage = max(0, min(100, percentage))

    # Determinar estado de carga
    if current > 0.001:
        state = "CHARGE"
    else:
        state = "DISCHARGE"

    # Mostrar resultado
    # print(f"{percentage:.1f}% - {state}")
    print(f"{int(percentage)}% - {state}")    
    
