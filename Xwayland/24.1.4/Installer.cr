class Target < ISM::Software

    module Default
        Libepoxy = "Libepoxy"
        LibepoxyEnabled = "true"
        LibepoxyDisabled = "false"
        Libtirpc = "Libtirpc"
        LibtirpcEnabled = "true"
        LibtirpcDisabled = "false"
        Mesa = "Mesa"
        GlxEnabled = "-Dglx=true"
        GlxDisabled = "-Dglx=false"
    end

    def prepare
        @buildDirectory = true
        super
    rescue ismFailure
        ISM::Error.propagate(ismFailure)
    end

    def configure
        super

        libepoxyMode = Default::LibepoxyDisabled

        if option(name: Default::Libepoxy)
            libepoxyMode = Default::LibepoxyEnabled
        end

        libtirpcMode = Default::LibtirpcDisabled

        if option(name: Default::Libtirpc)
            libtirpcMode = Default::LibtirpcEnabled
        end

        glxMode = Default::GlxDisabled

        if option(name: Default::Mesa)
            glxMode = Default::GlxEnabled
        end

        runMesonCommand(arguments:  "setup                                              \
                                    --reconfigure                                       \
                                    #{@buildDirectoryNames["MainBuild"]}                \
                                    --prefix=/usr                                       \
                                    --buildtype=release                                 \
                                    -Dxkb_output_dir=/var/lib/xkb                       \
                                    #{glxMode}                                          \
                                    -Dxdmcp=false                                       \
                                    -Dglamor=#{libepoxyMode}                            \
                                    -Dsecure-rpc=#{libtirpcMode}",
                        path:       sourcePath)
    rescue ismFailure
        ISM::Error.propagate(ismFailure)
    end

    def build
        super

        runNinjaCommand(path: buildPath)
    rescue ismFailure
        ISM::Error.propagate(ismFailure)
    end

    def prepareInstallation
        super

        runNinjaCommand(arguments:      "install",
                        path:           buildPath,
                        environment:    {"DESTDIR" => "#{stagedPath}"})

        createDirectory(path: "#{stagedPath}etc/sysconfig")

        createFilesData = <<-CODE
        /tmp/.X11-unix dir 1777 root root
        CODE
        writeFile(path: "#{stagedPath}etc/sysconfig/createfiles",data: createFilesData)
    rescue ismFailure
        ISM::Error.propagate(ismFailure)
    end

end
