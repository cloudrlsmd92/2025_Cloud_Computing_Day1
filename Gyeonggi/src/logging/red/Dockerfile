FROM public.ecr.aws/aws-observability/aws-for-fluent-bit:init-latest
ADD extra.conf /extra.conf
RUN echo '@INCLUDE /extra.conf' >> /fluent-bit/etc/fluent-bit.conf