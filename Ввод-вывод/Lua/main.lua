if #arg ~= 2 then
    io.stderr:write("Usage: lua main.lua INPUT OUTPUT\n")
    os.exit(1)
end

local counts = { INFO = 0, WARN = 0, ERROR = 0 }
for line in io.lines(arg[1]) do
    if not line:match("^%s*$") then
        local level = line:match("^(%u+)%s+")
        if not level or counts[level] == nil then
            error("Invalid log entry: " .. line)
        end
        counts[level] = counts[level] + 1
    end
end

local out = assert(io.open(arg[2], "w"))
for _, level in ipairs({"INFO", "WARN", "ERROR"}) do
    out:write(level, ": ", counts[level], "\n")
end
assert(out:close())
