const UserInputService = game:GetService("UserInputService")

const Drag = {}

function Drag.install(Client)
    function Client:_listen()
        local function matches(input)
            local drag = self._dragging
            if not drag then return false end
            if drag.Input.UserInputType == Enum.UserInputType.Touch then
                return input == drag.Input
            end
            return input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.MouseButton1
        end

        table.insert(self._connections, UserInputService.InputChanged:Connect(function(input)
            if matches(input) then
                local drag = self._dragging
                drag.Move(input.Position - drag.Start, input.Position)
            end
        end))

        table.insert(self._connections, UserInputService.InputEnded:Connect(function(input)
            if matches(input) and input.UserInputType ~= Enum.UserInputType.MouseMovement then
                local drag = self._dragging
                self._dragging = nil
                if drag.End then drag.End() end
            end
        end))
    end

    function Client:_drag(handle, onStart, onMove, onEnd)
        handle.InputBegan:Connect(function(input)
            local kind = input.UserInputType
            if self._dragging or (kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch) then
                return
            end
            self._dragging = { Input = input, Start = input.Position, Move = onMove, End = onEnd }
            onStart(input.Position)
        end)
    end
end

return Drag