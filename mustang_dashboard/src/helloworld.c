
#include <stdio.h>
#include "platform.h"
#include "sleep.h"
#include "xil_io.h"
#include "xil_printf.h"

//GPIO base addresses

#define BUTTON_BASE 0x41200000
#define LED_BASE 0x41210000
#define SWITCH_BASE 0x41220000

//GPIO direction registers

#define BUTTON_TRI (BUTTON_BASE +0x04)
#define LED_TRI (LED_BASE +0x04)
#define SWITCH_TRI (SWITCH_BASE +0x04)

//Dashboard address

#define DASHBOARD_BASE 0x43C00000

//Dash Registers

#define CONTROL (DASHBOARD_BASE + 0x00)
#define SPEED (DASHBOARD_BASE + 0x04)
#define RPM (DASHBOARD_BASE + 0x08)
#define FUEL (DASHBOARD_BASE + 0x0C)
#define TEMP (DASHBOARD_BASE + 0x10)
#define GEAR (DASHBOARD_BASE + 0x14)
#define WARNINGS (DASHBOARD_BASE + 0x18)

int main()
{
	init_platform();
//Config GPIO directions

	Xil_Out32(BUTTON_TRI,0x0F);
	Xil_Out32(SWITCH_TRI,0x0F);
	Xil_Out32(LED_TRI,0x00);

//LED Turn off

	Xil_Out32(LED_BASE, 0x00);

//Dash Reset

	Xil_Out32(CONTROL,0x01);
	Xil_Out32(GEAR,0);

	usleep(1000);

//release

	Xil_Out32(CONTROL,0x00);
	xil_printf("Dashboard\r\n");

	unsigned int buttons;
	unsigned int switches;
	unsigned int previous_buttons =0;
	unsigned int control;
	unsigned int warnings;
	unsigned int leds;
	unsigned int gear =0;
	unsigned int counter =0;

	while(1)
	{

		//inputs

		buttons =Xil_In32(BUTTON_BASE);
		switches =Xil_In32(SWITCH_BASE);
		control =0;
		leds =0;

		//Ignition OFF

		if (!(switches & 0x01)|| (switches & 0x02))
		{
			control =0x01;
			gear =0;
		}

		else
		{
			//LED

			leds=0x01;

			//accelerate

			if (buttons & 0x01)
				control |=0x02;

			//brake

			if (buttons & 0x02)
				control |=0x04;

			//Shift up

			if ((buttons & 0x04) &&
					!(previous_buttons & 0x04))
			{
				if (gear <6)
					gear++;
			}

			//Shift down

			if((buttons & 0x08) && !(previous_buttons & 0x08))
			{
				if (gear >0)
					gear--;
			}
			}

		// write dashboard

		Xil_Out32(GEAR,gear);
		Xil_Out32(CONTROL, control);

		//register warnings

		warnings = Xil_In32(WARNINGS);

		//Warning LED

		if(control !=0x01)
		{
			if(warnings &0x01)
				leds |= 0x02;

			if(warnings & 0x02)
				leds |=0x04;
			if(warnings & 0x04)
				leds|=0x08;
		}

		Xil_Out32(LED_BASE, leds);

		//Print dash
		counter ++;
		if(counter >= 20)
		{
            xil_printf("\r\n Dashboard \r\n");
            xil_printf("Speed:%d MPH\r\n", Xil_In32(SPEED));
            xil_printf("RPM:%d\r\n", Xil_In32(RPM));
            xil_printf("Gear:%d\r\n", gear);
            xil_printf("Fuel:%d%%\r\n", Xil_In32(FUEL));
            xil_printf("Temp:%d F\r\n", Xil_In32(TEMP));
            xil_printf("Warnings:0x%x\r\n", warnings);
            counter = 0;
		}
		previous_buttons =buttons;
		usleep(50000);

	}

	return 0;

}
