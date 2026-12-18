local RunService = game:GetService("RunService")
local React = require("@packages/React")

local useBinding = React.useBinding
local useCallback = React.useCallback
local useEffect = React.useEffect
local useRef = React.useRef

-----------------------------------------

type SpringConfig = {
	stiffness: number?,
	damping: number?,
	precision: number?,
	velocityPrecision: number?,
	substeps: number?,
}

type SpringProgressController = {
	getPosition: () -> number,
	setImmediate: (value: number) -> (),
	setGoal: (goal: number, velocity: number?) -> (),
	stop: () -> (),
}

-----------------------------------------

-- Some ufff
local DEFAULT_STIFFNESS = 420
local DEFAULT_DAMPING = 34
local DEFAULT_PRECISION = 5e-4
local DEFAULT_VELOCITY_PRECISION = 5e-3
local DEFAULT_SUBSTEPS = 2

local function useSpringProgress(
	initialValue: number,
	config: SpringConfig?
): (React.Binding<number>, SpringProgressController)
	config = config or {}

	local stiffness = config.stiffness or DEFAULT_STIFFNESS
	local damping = config.damping or DEFAULT_DAMPING
	local precision = config.precision or DEFAULT_PRECISION
	local velocityPrecision = config.velocityPrecision or DEFAULT_VELOCITY_PRECISION
	local substeps = math.max(1, config.substeps or DEFAULT_SUBSTEPS)

	local target = useRef(initialValue)

	local progress, setProgress = useBinding(initialValue)

	local stateRef = useRef({
		position = initialValue,
		velocity = 0,
		goal = initialValue,
		connection = nil :: RBXScriptConnection?,
	})

	local stop = useCallback(function()
		local state = stateRef.current
		if state.connection then
			state.connection:Disconnect()
			state.connection = nil
		end
		state.velocity = 0
	end, {})

	local setGoal = useCallback(function(goal: number, velocity: number?)
		local state = stateRef.current
		state.goal = goal
		state.velocity = velocity or 0

		if state.connection then
			return
		end

		state.connection = RunService.Heartbeat:Connect(function(dt)
			local h = math.min(dt, 1 / 30) / substeps

			for _ = 1, substeps do
				local force = -stiffness * (state.position - state.goal) - damping * state.velocity
				state.velocity += force * h
				state.position += state.velocity * h
			end

			if math.abs(state.position - state.goal) < precision and math.abs(state.velocity) < velocityPrecision then
				state.position = state.goal
				stop()
			end

			setProgress(state.position)
		end)
	end, { stiffness, damping, precision, velocityPrecision, substeps, stop, setProgress })

	local setImmediate = useCallback(function(value: number)
		stop()
		local state = stateRef.current
		state.position = value
		state.goal = value
		setProgress(value)
	end, { stop, setProgress })

	-- Get the current position of the spring
	local getPosition = useCallback(function()
		return stateRef.current.position
	end, {})

	-- Follow external changes to the target value
	useEffect(function()
		local targetValue = target.current
		if targetValue ~= nil and targetValue ~= stateRef.current.goal then
			setGoal(targetValue, 0)
		end
		return nil
	end, { target, setGoal })

	-- Stop the spring when the component unmounts
	useEffect(function()
		return function()
			stop()
		end
	end, { stop })

	return progress,
		{
			getPosition = getPosition,
			setImmediate = setImmediate,
			setGoal = setGoal,
			stop = stop,
		}
end

return useSpringProgress
