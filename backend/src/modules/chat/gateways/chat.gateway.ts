import { forwardRef, Inject } from '@nestjs/common';
import {
  ConnectedSocket,
  MessageBody,
  OnGatewayConnection,
  OnGatewayInit,
  SubscribeMessage,
  WebSocketGateway,
  WebSocketServer,
} from '@nestjs/websockets';
import { ConfigService } from '@nestjs/config';
import { JwtService } from '@nestjs/jwt';
import { Server, Socket } from 'socket.io';
import { ChatService } from '../services/chat.service';
import { RoleRepository } from '../../roles/role.repository';
import { roleFor } from '../../../common/constants/permissions';
import { UserRepository } from '../../users/repositories/user.repository';

@WebSocketGateway({
  namespace: '/chat',
  cors: {
    origin: process.env.FRONTEND_URL ?? 'http://localhost:3000',
    credentials: true,
  },
})
export class ChatGateway implements OnGatewayInit, OnGatewayConnection {
  @WebSocketServer()
  server: Server;

  constructor(
    @Inject(forwardRef(() => ChatService))
    private readonly chatService: ChatService,
    private readonly jwtService: JwtService,
    private readonly config: ConfigService,
    private readonly userRepository: UserRepository,
    private readonly roles: RoleRepository,
  ) {}

  /**
   * Xác thực trước khi socket kết nối xong. Vai trò và trạng thái khoá được đọc
   * từ CSDL, không tin vai trò ghi trong token.
   */
  afterInit(server: Server) {
    server.use((socket, next) => {
      const token = socket.handshake.auth?.token as string | undefined;
      if (!token) return next();
      this.authenticate(socket, token).then(
        () => next(),
        () => next(new Error('Unauthorized')),
      );
    });
  }

  private async authenticate(socket: Socket, token: string) {
    const payload = this.jwtService.verify<{ sub: string }>(token, {
      secret: this.config.getOrThrow<string>('jwt.secret'),
    });
    const user = await this.userRepository.findById(payload.sub);
    if (!user || !user.isActive) throw new Error('Unauthorized');
    socket.data.userId = user.id;
    const permissions = await this.roles.permissionsOf(user);
    socket.data.role = roleFor({ role: user.role, permissions }, 'chat.support');
  }

  /** Ngắt socket đang mở của tài khoản vừa bị khoá, xoá hoặc đổi quyền. */
  disconnectUser(userId: string) {
    this.server?.in(`user:${userId}`).disconnectSockets(true);
  }

  handleConnection(client: Socket) {
    const guestId = client.handshake.auth?.guestId as string | undefined;
    const userId = client.data.userId as string | undefined;

    if (userId) {
      client.join(`user:${userId}`);
      if (client.data.role === 'admin' || client.data.role === 'staff') {
        client.join('admin:inbox');
      }
      return;
    }

    if (guestId) {
      client.data.guestId = guestId;
      client.data.role = 'guest';
      client.data.userId = guestId;
      return;
    }

    client.disconnect();
  }

  broadcastMessage(
    conversationId: string,
    message: Awaited<ReturnType<ChatService['sendMessage']>>,
  ) {
    this.server
      .to(`conversation:${conversationId}`)
      .emit('message:new', message);
    this.server
      .to(`conversation:${conversationId}`)
      .emit('new_message', message);
    this.server.to('admin:inbox').emit('conversation:updated', {
      conversationId,
      message,
    });
  }

  @SubscribeMessage('chat:join')
  handleChatJoin(
    @ConnectedSocket() client: Socket,
    @MessageBody() data: { conversationId: string },
  ) {
    return this.joinConversation(client, data);
  }

  @SubscribeMessage('join_conversation')
  handleLegacyJoin(
    @ConnectedSocket() client: Socket,
    @MessageBody() data: { conversationId: string },
  ) {
    return this.joinConversation(client, data);
  }

  private joinConversation(
    client: Socket,
    data: { conversationId: string },
  ) {
    if (!client.data.userId && !client.data.guestId) {
      return { event: 'error', data: 'Unauthorized' };
    }
    client.join(`conversation:${data.conversationId}`);
    return { event: 'joined', data };
  }

  @SubscribeMessage('admin:join')
  handleAdminJoin(@ConnectedSocket() client: Socket) {
    const role = client.data.role as string | undefined;
    if (role !== 'admin' && role !== 'staff') {
      return { event: 'error', data: 'Unauthorized' };
    }
    client.join('admin:inbox');
    return { event: 'joined', data: { room: 'admin:inbox' } };
  }

  @SubscribeMessage('chat:message')
  async handleChatMessage(
    @ConnectedSocket() client: Socket,
    @MessageBody()
    payload: {
      conversationId: string;
      content?: string;
      imageUrl?: string;
      productId?: string;
    },
  ) {
    const senderId = (client.data.userId ?? client.data.guestId) as
      | string
      | undefined;
    const role = client.data.role as string | undefined;

    if (!senderId) {
      return { event: 'error', data: 'Unauthorized' };
    }

    const senderRole =
      role === 'admin' || role === 'staff' ? 'admin' : 'customer';

    const message = await this.chatService.sendMessage(senderId, senderRole, {
      conversationId: payload.conversationId,
      content: payload.content,
      imageUrl: payload.imageUrl,
      productId: payload.productId,
    });

    return { event: 'message_sent', data: message };
  }

  @SubscribeMessage('send_message')
  async handleLegacyMessage(
    @ConnectedSocket() client: Socket,
    @MessageBody()
    payload: {
      conversationId: string;
      content?: string;
      imageUrl?: string;
      productId?: string;
    },
  ) {
    return this.handleChatMessage(client, payload);
  }

  @SubscribeMessage('admin:message')
  async handleAdminMessage(
    @ConnectedSocket() client: Socket,
    @MessageBody()
    payload: { conversationId: string; content?: string },
  ) {
    const senderId = client.data.userId as string | undefined;
    const role = client.data.role as string | undefined;

    if (!senderId || (role !== 'admin' && role !== 'staff')) {
      return { event: 'error', data: 'Unauthorized' };
    }

    const message = await this.chatService.sendMessage(senderId, 'admin', {
      conversationId: payload.conversationId,
      content: payload.content,
    });

    return { event: 'message_sent', data: message };
  }
}
