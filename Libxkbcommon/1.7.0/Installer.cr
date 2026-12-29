class Target < ISM::Software

    def configure
        super

        runMesonCommand(arguments:  "setup --wrap-mode=nofallback                                                      \
                                    --reconfigure                                               \
                                    #{buildPath}                        \
                                    --prefix=/usr                                               \
                                    --buildtype=release                                         \
                                    -Denable-x11=#{option(name: "Libxcb") ? "true" : "false"}         \
                                    -Denable-wayland=#{option(name: "Wayland") ? "true" : "false"}    \
                                    -Denable-docs=false",
                        path:       sourcePath)
    end
    
    def build
        super

        runNinjaCommand(path: buildPath)
    end
    
    def prepareInstallation
        super

        runNinjaCommand(arguments:      "install",
                        path:           buildPath,
                        environment:    {"DESTDIR" => "#{stagedPath}"})
    end

end
