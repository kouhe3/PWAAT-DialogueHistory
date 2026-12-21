using InControl;

namespace PWAATDialogueHistory
{
    internal static class GamepadInput
    {
        public const InputControlType ToggleButton = InputControlType.LeftStickButton;
        public const InputControlType CloseButton = InputControlType.Action2;

        public static InputDevice ActiveDevice
        {
            get
            {
                try
                {
                    InputDevice device = InputManager.ActiveDevice;
                    if (device != null && device.IsAttached) return device;
                }
                catch
                {
                }
                return null;
            }
        }

        public static bool IsTogglePressed()
        {
            return WasPressed(ToggleButton);
        }

        public static bool IsClosePressed()
        {
            return WasPressed(CloseButton);
        }

        public static bool IsPressed(InputControlType type)
        {
            try
            {
                InputDevice device = ActiveDevice;
                if (device == null) return false;
                InputControl control = device.GetControl(type);
                return control != null && control.IsPressed;
            }
            catch
            {
                return false;
            }
        }

        public static bool WasPressed(InputControlType type)
        {
            try
            {
                InputDevice device = ActiveDevice;
                if (device == null) return false;
                InputControl control = device.GetControl(type);
                return control != null && control.WasPressed;
            }
            catch
            {
                return false;
            }
        }

        public static bool WasPressedOrRepeated(InputControl control)
        {
            return control != null && (control.WasPressed || control.WasRepeated);
        }
    }
}
