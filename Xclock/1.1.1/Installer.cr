class Target < ISM::Software

    module Default
        PlatformOptions = "--without-xft --without-xkb"
    end

    def configure
        super

        runLocalTool(name: "Configure",
                     arguments: "--prefix=/usr          \
                                 #{Default::PlatformOptions} \
                                 --sysconfdir=/etc       \
                                 --localstatedir=/var    \
                                 --disable-static",
                     path: inSourceBuildPath)
    end

    def build
        super

        runMakeCommand(path: inSourceBuildPath)
    end

    def prepareInstallation
        super

        runMakeCommand( arguments:  "DESTDIR=#{stagedPath} install",
                    path:       inSourceBuildPath)
    end

end
