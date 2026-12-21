class Target < ISM::Software

    module Default
        PlatformOptions = "--without-xft --without-xkb"
    end

    def configure
        super

        configureSource(arguments:  "--prefix=/usr          \
                                    #{Default::PlatformOptions} \
                                    --sysconfdir=/etc       \
                                    --localstatedir=/var    \
                                    --disable-static",
                        path:       buildDirectoryPath)
    rescue ismFailure
        ISM::Error.propagate(ismFailure)
    end

    def build
        super

        makeSource(path: buildDirectoryPath)
    rescue ismFailure
        ISM::Error.propagate(ismFailure)
    end

    def prepareInstallation
        super

        makeSource( arguments:  "DESTDIR=#{builtSoftwareDirectoryPath}#{rootPath} install",
                    path:       buildDirectoryPath)
    rescue ismFailure
        ISM::Error.propagate(ismFailure)
    end

end
