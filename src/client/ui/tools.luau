local function linearGradient(b: Color3, e: Color3)
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, b),
		ColorSequenceKeypoint.new(1, e),
	})
end

return {
	linearGradient = linearGradient,
}
