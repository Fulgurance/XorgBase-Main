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
                     path: buildPath)
    end

    def build
        super

        runMakeCommand(path: buildPath)
    end

    def prepareInstallation
        super

        runMakeCommand( arguments:  "DESTDIR=#{stagedPath} install",
                    path:       buildPath)
    end

end
