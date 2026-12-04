using OrbitConvert.App.Services;

namespace OrbitConvert.App.Tests;

public class AppStartupTests
{
    [Theory]
    [InlineData("", true, true)]
    [InlineData("--background", true, false)]
    [InlineData("--background --settings", true, true)]
    [InlineData("--background", false, true)]
    public void Main_window_visibility_matches_launch_mode(string arguments, bool firstLaunch, bool expected)
    {
        var options = CommandLine.Parse(arguments.Split(' ', StringSplitOptions.RemoveEmptyEntries));

        Assert.Equal(expected, OrbitConvert.App.App.ShouldShowMainWindow(options, firstLaunch));
    }
}
